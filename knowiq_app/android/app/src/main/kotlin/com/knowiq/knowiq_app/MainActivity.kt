package com.knowiq.knowiq_app

import android.Manifest
import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Calendar
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicLong
import java.util.concurrent.atomic.AtomicReference
import kotlin.math.PI
import kotlin.math.min
import kotlin.math.sin

class MainActivity : FlutterActivity() {
    companion object {
        private const val SOUND_CHANNEL = "com.knowiq.knowiq_app/sound_fx"
        private const val WIDGET_CHANNEL = "com.knowiq.knowiq_app/widget"
        private const val REMINDER_CHANNEL = "com.knowiq.knowiq_app/reminders"
        private const val SAMPLE_RATE = 22050
        private const val REMINDER_REQ_CODE = 7002
    }

    private val audioExecutor: ExecutorService = Executors.newSingleThreadExecutor()
    private val activeTrack = AtomicReference<AudioTrack?>(null)
    private val playGeneration = AtomicLong(0)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SOUND_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "playTap" -> {
                        playNotesAsync(listOf(Triple(660.0, 28, 0.16)))
                        result.success(null)
                    }
                    "playChime" -> {
                        val positive = call.argument<Boolean>("positive") ?: true
                        if (positive) {
                            playNotesAsync(
                                listOf(
                                    Triple(523.25, 110, 0.25),
                                    Triple(659.25, 175, 0.28),
                                )
                            )
                        } else {
                            playNotesAsync(listOf(Triple(311.13, 130, 0.20)))
                        }
                        result.success(null)
                    }
                    "playCelebration" -> {
                        playNotesAsync(
                            listOf(
                                Triple(523.25, 90, 0.24),
                                Triple(659.25, 90, 0.26),
                                Triple(783.99, 180, 0.28),
                            )
                        )
                        result.success(null)
                    }
                    "playToneSequence" -> {
                        val steps = call.argument<List<Int>>("steps") ?: emptyList()
                        val freqMap = mapOf(
                            1 to 261.63,
                            2 to 329.63,
                            3 to 392.00,
                            4 to 523.25,
                        )
                        val notes = steps.map { step ->
                            Triple(freqMap[step] ?: 329.63, 220, 0.26)
                        }
                        playNotesAsync(notes, gapMs = 55)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateHomeWidget" -> {
                        try {
                            val manager = AppWidgetManager.getInstance(this)
                            val provider = ComponentName(this, KnowIQWidgetProvider::class.java)
                            val ids = manager.getAppWidgetIds(provider)
                            if (ids.isNotEmpty()) {
                                val intent = Intent(this, KnowIQWidgetProvider::class.java).apply {
                                    action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                                    putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                                }
                                sendBroadcast(intent)
                            }
                            result.success(ids.isNotEmpty())
                        } catch (_: Throwable) {
                            result.success(false)
                        }
                    }
                    "pinHomeWidget" -> {
                        try {
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                val manager = AppWidgetManager.getInstance(this)
                                val provider = ComponentName(this, KnowIQWidgetProvider::class.java)
                                if (manager.isRequestPinAppWidgetSupported) {
                                    val ok = manager.requestPinAppWidget(provider, null, null)
                                    result.success(ok)
                                    return@setMethodCallHandler
                                }
                            }
                            result.success(false)
                        } catch (_: Throwable) {
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, REMINDER_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scheduleDailyReminder" -> {
                        val hour = (call.argument<Int>("hour") ?: 18).coerceIn(7, 22)
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        updateDailyReminderAlarm(hour = hour, enabled = enabled)
                        result.success(null)
                    }
                    "cancelDailyReminder" -> {
                        updateDailyReminderAlarm(hour = 18, enabled = false)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun updateDailyReminderAlarm(hour: Int, enabled: Boolean) {
        try {
            val alarmManager = getSystemService(Context.ALARM_SERVICE) as? AlarmManager ?: return
            val intent = Intent(this, ReminderReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                this,
                REMINDER_REQ_CODE,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            if (!enabled) {
                alarmManager.cancel(pendingIntent)
                return
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                PackageManager.PERMISSION_GRANTED
            ) {
                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
            }
            val cal = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, hour)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
                if (timeInMillis <= System.currentTimeMillis()) {
                    add(Calendar.DAY_OF_YEAR, 1)
                }
            }
            alarmManager.setInexactRepeating(
                AlarmManager.RTC_WAKEUP,
                cal.timeInMillis,
                AlarmManager.INTERVAL_DAY,
                pendingIntent,
            )
        } catch (_: Throwable) {
            // Scheduling reminders must never crash UI flows.
        }
    }

    override fun onDestroy() {
        releaseActiveTrack()
        audioExecutor.shutdownNow()
        super.onDestroy()
    }

    private fun releaseActiveTrack() {
        val track = activeTrack.getAndSet(null) ?: return
        try {
            track.stop()
        } catch (_: Throwable) {
        }
        try {
            track.release()
        } catch (_: Throwable) {
        }
    }

    private fun playNotesAsync(
        notes: List<Triple<Double, Int, Double>>,
        gapMs: Int = 18,
    ) {
        if (notes.isEmpty() || audioExecutor.isShutdown) return
        val gen = playGeneration.incrementAndGet()
        releaseActiveTrack()
        audioExecutor.execute {
            if (playGeneration.get() != gen) return@execute
            try {
                val gapSamples = (SAMPLE_RATE * gapMs) / 1000
                val noteBuffers = notes.map { (freq, durMs, gain) ->
                    synthesizeSine(freq, durMs, gain)
                }
                val totalSamples = noteBuffers.sumOf { it.size } +
                    gapSamples * (noteBuffers.size - 1).coerceAtLeast(0)
                if (totalSamples <= 0 || playGeneration.get() != gen) return@execute

                val pcm = ShortArray(totalSamples)
                var offset = 0
                for ((idx, buf) in noteBuffers.withIndex()) {
                    buf.copyInto(pcm, offset)
                    offset += buf.size
                    if (idx < noteBuffers.lastIndex) {
                        offset += gapSamples
                    }
                }

                val bufferBytes = pcm.size * 2
                val attrs = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
                val format = AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(SAMPLE_RATE)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                    .build()

                val track = AudioTrack.Builder()
                    .setAudioAttributes(attrs)
                    .setAudioFormat(format)
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .setBufferSizeInBytes(bufferBytes)
                    .build()

                activeTrack.set(track)
                try {
                    track.write(pcm, 0, pcm.size)
                    track.play()
                    val endAt = System.currentTimeMillis() + (totalSamples * 1000L) / SAMPLE_RATE + 40L
                    while (System.currentTimeMillis() < endAt && playGeneration.get() == gen) {
                        Thread.sleep(20L)
                    }
                } finally {
                    if (activeTrack.compareAndSet(track, null)) {
                        try {
                            track.stop()
                        } catch (_: Throwable) {
                        }
                        try {
                            track.release()
                        } catch (_: Throwable) {
                        }
                    }
                }
            } catch (_: Throwable) {
                // Audio playback must never crash gameplay if device audio is unavailable.
            }
        }
    }

    private fun synthesizeSine(freqHz: Double, durationMs: Int, peakGain: Double): ShortArray {
        val count = ((SAMPLE_RATE * durationMs) / 1000).coerceAtLeast(1)
        val fadeSamples = min(count / 4, (SAMPLE_RATE * 14) / 1000).coerceAtLeast(1)
        val out = ShortArray(count)
        for (i in 0 until count) {
            val env = when {
                i < fadeSamples -> i.toDouble() / fadeSamples
                i > count - fadeSamples -> (count - 1 - i).toDouble() / fadeSamples
                else -> 1.0
            }
            val sample = sin(2.0 * PI * freqHz * i / SAMPLE_RATE) * peakGain * env
            out[i] = (sample * Short.MAX_VALUE).toInt()
                .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
                .toShort()
        }
        return out
    }
}
