package app.timetracker.time_tracker

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** F-WG07 오늘 타임라인 4×4 (설계 22 3절): 앱이 그린 오늘 하루 그림, 누르면 오늘 보기. */
class TodayTimelineWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val date = widgetData.getString("timeline_date", null) ?: ""
        for (id in appWidgetIds) {
            WidgetSupport.saveAspect(context, appWidgetManager, id, "timeline_aspect")
            val views = RemoteViews(context.packageName, R.layout.widget_timeline)
            WidgetSupport.bindImage(views, widgetData, "timeline_image")
            WidgetSupport.open(context, views, R.id.root, "today", date)
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    override fun onAppWidgetOptionsChanged(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        WidgetSupport.saveAspect(context, appWidgetManager, appWidgetId, "timeline_aspect")
    }
}
