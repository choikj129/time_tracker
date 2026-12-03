package app.timetracker.time_tracker

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** 인터랙티브 위젯 공통 (설계 14): 버튼은 앱을 열지 않고 Dart 배경 처리(timetracker://widget/…)로 보낸다. */
internal object InteractiveSupport {
    fun background(context: Context, views: RemoteViews, viewId: Int, path: String) {
        views.setOnClickPendingIntent(viewId, HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("timetracker://widget/$path")))
    }

    fun s(data: SharedPreferences, key: String): String = data.getString(key, "") ?: ""
}

/** F-WG03 오늘 위젯 4×2: 날짜·합계·지금(다음) 목표 + [✓ 했어요]. 그 밖 탭 = 오늘 보기. */
class TodayWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val s = { k: String -> InteractiveSupport.s(widgetData, k) }
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_today)
            if (s("today_title").isNotEmpty()) {
                views.setTextViewText(R.id.today_title, s("today_title"))
                views.setTextViewText(R.id.today_totals, s("today_totals"))
                views.setTextViewText(R.id.today_block_text, s("today_block_text"))
            }
            val label = s("today_block_label")
            views.setViewVisibility(R.id.today_block_label, if (label.isEmpty()) View.GONE else View.VISIBLE)
            views.setTextViewText(R.id.today_block_label, label)
            val blockId = s("today_block_id")
            views.setViewVisibility(R.id.today_done, if (blockId.isEmpty()) View.GONE else View.VISIBLE)
            if (blockId.isNotEmpty()) InteractiveSupport.background(context, views, R.id.today_done, "done?id=$blockId")
            WidgetSupport.open(context, views, R.id.root, "today", s("iw_date"))
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}

/** F-WG04 타이머 위젯 4×1: 실행 중 = 경과(Chronometer) + [멈추기], 아니면 즐겨찾기 버튼(시작). */
class TimerWidgetProvider : HomeWidgetProvider() {
    private val favIds = intArrayOf(R.id.fav0, R.id.fav1, R.id.fav2, R.id.fav3)

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val s = { k: String -> InteractiveSupport.s(widgetData, k) }
        val running = s("timer_running") == "1"
        val start = s("timer_start").toLongOrNull()
        val favCount = s("fav_count").toIntOrNull() ?: 0
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_timer)
            views.setViewVisibility(R.id.timer_running, if (running) View.VISIBLE else View.GONE)
            views.setViewVisibility(R.id.timer_idle, if (running) View.GONE else View.VISIBLE)
            if (running && start != null) {
                views.setTextViewText(R.id.timer_label, "${s("timer_label")} 하는 중")
                // 시작 시각(벽시계) → elapsedRealtime 기준으로 바꿔 초 단위로 흐르게
                val base = SystemClock.elapsedRealtime() - (System.currentTimeMillis() - start)
                views.setChronometer(R.id.timer_chrono, base, null, true)
                InteractiveSupport.background(context, views, R.id.timer_stop, "stop")
            } else {
                views.setChronometer(R.id.timer_chrono, SystemClock.elapsedRealtime(), null, false)
                views.setTextViewText(R.id.timer_hint, if (favCount == 0) "앱에서 즐겨찾기를 고르면 여기서 시작해요" else "시작")
            }
            for (i in favIds.indices) {
                val catId = s("fav_${i}_id")
                if (i < favCount && catId.isNotEmpty()) {
                    views.setViewVisibility(favIds[i], View.VISIBLE)
                    views.setTextViewText(favIds[i], s("fav_${i}_label"))
                    InteractiveSupport.background(context, views, favIds[i], "start?cat=$catId")
                } else {
                    views.setViewVisibility(favIds[i], View.GONE)
                }
            }
            WidgetSupport.open(context, views, R.id.root, "today", "")
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}

/** F-WG05 챌린지 위젯 4×2: 이번 달 챌린지 3개 + 연속일 + 오늘 체크 토글. 그 밖 탭 = ③ Challenges. */
class ChallengeWidgetProvider : HomeWidgetProvider() {
    private val rows = intArrayOf(R.id.ch_row0, R.id.ch_row1, R.id.ch_row2)
    private val titles = intArrayOf(R.id.ch_title0, R.id.ch_title1, R.id.ch_title2)
    private val streaks = intArrayOf(R.id.ch_streak0, R.id.ch_streak1, R.id.ch_streak2)
    private val checks = intArrayOf(R.id.ch_check0, R.id.ch_check1, R.id.ch_check2)

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val s = { k: String -> InteractiveSupport.s(widgetData, k) }
        val count = s("ch_count").toIntOrNull()
        val date = s("iw_date")
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.widget_challenge)
            views.setViewVisibility(R.id.ch_empty, if (count == null || count == 0) View.VISIBLE else View.GONE)
            if (count == 0) views.setTextViewText(R.id.ch_empty, "이번 달 챌린지를 적어 보세요")
            for (i in rows.indices) {
                if (count != null && i < count) {
                    val checked = s("ch_${i}_checked") == "1"
                    views.setViewVisibility(rows[i], View.VISIBLE)
                    views.setTextViewText(titles[i], s("ch_${i}_title"))
                    views.setTextViewText(streaks[i], "연속 ${s("ch_${i}_streak")}일")
                    views.setTextViewText(checks[i], if (checked) "✓" else "")
                    views.setInt(checks[i], "setBackgroundResource", if (checked) R.drawable.widget_check_on else R.drawable.widget_check_off)
                    InteractiveSupport.background(context, views, checks[i], "check?ch=${s("ch_${i}_id")}&date=$date")
                } else {
                    views.setViewVisibility(rows[i], View.GONE)
                }
            }
            val more = s("ch_more").toIntOrNull() ?: 0
            views.setViewVisibility(R.id.ch_more, if (more > 0) View.VISIBLE else View.GONE)
            views.setTextViewText(R.id.ch_more, "외 ${more}개")
            WidgetSupport.open(context, views, R.id.root, "challenges", date)
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
