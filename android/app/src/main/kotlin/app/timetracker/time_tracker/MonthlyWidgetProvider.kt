package app.timetracker.time_tracker

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.os.Bundle
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

/** W-02 월간 캘린더 (09-m6 1절). 머리 = ③ Calendar, 날짜 칸 = 그날 오늘 보기. */
class MonthlyWidgetProvider : HomeWidgetProvider() {
    private val cellIds = intArrayOf(R.id.cell0, R.id.cell1, R.id.cell2, R.id.cell3, R.id.cell4, R.id.cell5, R.id.cell6, R.id.cell7, R.id.cell8, R.id.cell9, R.id.cell10, R.id.cell11, R.id.cell12, R.id.cell13, R.id.cell14, R.id.cell15, R.id.cell16, R.id.cell17, R.id.cell18, R.id.cell19, R.id.cell20, R.id.cell21, R.id.cell22, R.id.cell23, R.id.cell24, R.id.cell25, R.id.cell26, R.id.cell27, R.id.cell28, R.id.cell29, R.id.cell30, R.id.cell31, R.id.cell32, R.id.cell33, R.id.cell34, R.id.cell35, R.id.cell36, R.id.cell37, R.id.cell38, R.id.cell39, R.id.cell40, R.id.cell41)

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val dates = WidgetSupport.dates(widgetData, "monthly_dates")
        // 위젯이 보여 주는 달의 1일 (격자 첫 칸은 전달일 수 있음)
        val monthFirst = WidgetSupport.dates(widgetData, "monthly_month").firstOrNull() ?: ""
        for (id in appWidgetIds) {
            WidgetSupport.saveAspect(context, appWidgetManager, id, "monthly_aspect")
            val views = RemoteViews(context.packageName, R.layout.widget_monthly)
            WidgetSupport.bindImage(views, widgetData, "monthly_image")
            WidgetSupport.open(context, views, R.id.header, "calendar", monthFirst)
            for (i in cellIds.indices) {
                val date = dates.getOrNull(i) ?: ""
                // 빈 칸(달력 줄 밖)은 Calendar로
                WidgetSupport.open(context, views, cellIds[i], if (date.isEmpty()) "calendar" else "today", if (date.isEmpty()) monthFirst else date)
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    override fun onAppWidgetOptionsChanged(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle) {
        super.onAppWidgetOptionsChanged(context, appWidgetManager, appWidgetId, newOptions)
        WidgetSupport.saveAspect(context, appWidgetManager, appWidgetId, "monthly_aspect")
    }
}
