package app.timetracker.time_tracker

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** W-01 주간 타임테이블 (09-m6 1절). 머리 = ④ Weekly, 요일 열 = 그날 오늘 보기. */
class WeeklyWidgetProvider : HomeWidgetProvider() {
    private val dayIds = intArrayOf(R.id.day0, R.id.day1, R.id.day2, R.id.day3, R.id.day4, R.id.day5, R.id.day6)

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val dates = WidgetSupport.dates(widgetData, "weekly_dates")
        for (id in appWidgetIds) {
            WidgetSupport.saveAspect(context, appWidgetManager, id, "weekly_aspect")
            val views = RemoteViews(context.packageName, R.layout.widget_weekly)
            WidgetSupport.bindImage(views, widgetData, "weekly_image")
            WidgetSupport.open(context, views, R.id.header, "weekly", dates.firstOrNull() ?: "")
            for (i in dayIds.indices) {
                WidgetSupport.open(context, views, dayIds[i], "today", dates.getOrNull(i) ?: "")
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    override fun onAppWidgetOptionsChanged(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        WidgetSupport.saveAspect(context, appWidgetManager, appWidgetId, "weekly_aspect")
    }
}
