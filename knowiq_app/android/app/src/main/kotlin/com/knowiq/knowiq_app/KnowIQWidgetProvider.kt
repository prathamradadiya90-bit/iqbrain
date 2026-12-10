package com.knowiq.knowiq_app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews

/**
 * Glanceable native Android Home Screen widget reading FlutterSharedPreferences.
 * Zero ads, zero sensitive child details, user-confirmed pin only (Android 8.0+).
 */
class KnowIQWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val streak = readLongSafe(prefs, "flutter.streak_days", 0L)
        val doneToday = try {
            prefs.getBoolean("flutter.done_today", false)
        } catch (_: ClassCastException) {
            false
        }
        val dayWord = if (streak == 1L) "day" else "days"
        val statusText = if (doneToday) "Done for today ✓" else "Today's 2-min task ready"

        val launchIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pendingIntent = PendingIntent.getActivity(
            context,
            0,
            launchIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.knowiq_widget).apply {
                setTextViewText(R.id.widget_title, "KnowIQ? • $streak $dayWord streak")
                setTextViewText(R.id.widget_status, statusText)
                setOnClickPendingIntent(R.id.knowiq_widget_root, pendingIntent)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }

    private fun readLongSafe(prefs: SharedPreferences, key: String, fallback: Long): Long {
        return try {
            prefs.getLong(key, fallback)
        } catch (_: ClassCastException) {
            try {
                prefs.getInt(key, fallback.toInt()).toLong()
            } catch (_: Throwable) {
                fallback
            }
        }
    }
}
