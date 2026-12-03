package app.timetracker.time_tracker

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import java.io.File

/** 홈 화면 위젯 공통 (설계 09-m6 2절): 앱이 그린 그림을 보여 주고, 칸마다 timetracker:// 주소로 앱을 연다. */
internal object WidgetSupport {
    /** 그림을 붙인다. 아직 없으면 안내 문구. */
    fun bindImage(views: RemoteViews, data: SharedPreferences, key: String) {
        val path = data.getString(key, null)
        val file = path?.let { File(it) }
        if (file != null && file.exists()) {
            val bitmap = BitmapFactory.decodeFile(file.absolutePath)
            if (bitmap != null) {
                views.setImageViewBitmap(R.id.image, bitmap)
                views.setViewVisibility(R.id.empty, View.GONE)
                return
            }
        }
        views.setViewVisibility(R.id.empty, View.VISIBLE)
    }

    /** 칸 날짜 목록 (쉼표 구분 yyyymmdd, 빈 칸 = ""). */
    fun dates(data: SharedPreferences, key: String): List<String> =
        data.getString(key, "")?.split(",") ?: emptyList()

    /**
     * 위젯 칸의 세로/가로 비율을 저장한다 (09-m6 2절 "위젯 비율"). 세로 화면 기준 = MIN_WIDTH × MAX_HEIGHT.
     * 앱이 다음에 그림을 그릴 때 이 비율로 그려 fitXY로 늘어나지 않게 한다.
     */
    fun saveAspect(context: Context, manager: AppWidgetManager, appWidgetId: Int, key: String) {
        val options = manager.getAppWidgetOptions(appWidgetId) ?: return
        val w = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
        val h = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
        if (w <= 0 || h <= 0) return
        context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            .edit().putString(key, (h.toFloat() / w.toFloat()).toString()).apply()
    }

    fun open(context: Context, views: RemoteViews, viewId: Int, page: String, date: String) {
        val uri = Uri.parse(if (date.isEmpty()) "timetracker://$page" else "timetracker://$page/$date")
        views.setOnClickPendingIntent(viewId, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, uri))
    }
}
