package com.knowiq.knowiq_app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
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
        val streak = prefs.getLong("flutter.streak_days", 0L)
        val doneToday = prefs.getBoolean("flutter.done_today", false)
        val statusText = if (doneToday) "Done for today" else "Today's 2-min task ready"

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, android.R.layout.simple_list_item_2).apply {
                setTextViewText(android.R.id.text1, "KnowIQ? • $streak day streak")
                setTextViewText(android.R.id.text2, statusText)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
