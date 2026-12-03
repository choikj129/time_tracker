package app.timetracker.time_tracker

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** F-WG06 주간 요약 4×2 (설계 17): 앱이 그린 요일별 집중·낭비 막대 그림, 누르면 ④ Weekly. */
class WeeklySummaryWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val first = WidgetSupport.dates(widgetData, "weekly_dates").firstOrNull() ?: ""
        for (id in appWidgetIds) {
            WidgetSupport.saveAspect(context, appWidgetManager, id, "summary_aspect")
            val views = RemoteViews(context.packageName, R.layout.widget_summary)
            WidgetSupport.bindImage(views, widgetData, "summary_image")
            WidgetSupport.open(context, views, R.id.root, "weekly", first)
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    override fun onAppWidgetOptionsChanged(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        WidgetSupport.saveAspect(context, appWidgetManager, appWidgetId, "summary_aspect")
    }
}
