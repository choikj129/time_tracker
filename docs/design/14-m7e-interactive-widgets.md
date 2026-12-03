# 설계 14. M7-4 — 인터랙티브 위젯 (P1, Android)

> 로드맵: [08-tech-roadmap.md](../planning/08-tech-roadmap.md) 3절 M7 ④. 근거: [06-notifications-widgets.md](../planning/06-notifications-widgets.md) 2절 F-WG03~05. 검증: REQ-HW-04~06, TC-HW-08~14. 작성 2026-12-02.

## 1. 범위 (붙는 곳)
| ID | 위젯 | 크기 | 내용 | 버튼(앱 안 열림) / 탭 |
|---|---|---|---|---|
| F-WG03 | 오늘 | 4×2 | "12/1 (화) 오늘", 오늘 집중·낭비 합계, **지금** 진행 중인 확인 안 한 목표(없으면 오늘 **다음** 목표) "14:00–16:00 📚 자소서" | [✓ 했어요] = 지금 목표를 했음(기록 생성, 했어요와 같은 규칙) / 그 밖 탭 → ④ 오늘 보기 |
| F-WG04 | 타이머 | 4×1 | 실행 중이면 "📚 공부 하는 중" + **경과 시간(초 단위로 흐름)** + [멈추기], 아니면 즐겨찾기 카테고리 버튼 최대 4개 | 카테고리 = 시작(실행 중이면 전환), [멈추기] = 기록 저장 / 그 밖 탭 → 오늘 보기 |
| F-WG05 | 챌린지 | 4×2 | 이번 달 챌린지 최대 3개: 제목 + 연속일 + 오늘 체크 칸 | 체크 칸 = 오늘 체크 토글 / 그 밖 탭 → ③ Challenges |
F-WG06(주간 요약)·iOS는 제외.

## 2. 방식 (구현 결정)
- **그림 대신 네이티브 뷰**: 칸이 적어 RemoteViews(`HomeWidgetProvider`)의 TextView·버튼으로 그린다(앱이 꺼져 있어도 버튼 뒤 바로 다시 그려야 하므로 Flutter 그림 렌더링을 쓰지 않음). 색은 밝은 "종이 잉크" 고정(위젯은 밝게, 설계 12), 글꼴은 시스템 글꼴(RemoteViews 제약).
- **데이터**: 앱(또는 버튼 처리)이 `loadInteractiveData(db, now)`로 계산해 문자열 키로 저장(`today_*`, `timer_*`, `fav_*`, `ch_*`) → 세 위젯 `updateWidget`. 주간·월간 그림 위젯과 같은 갱신기(DB 변경 2초 모음)에서 함께 갱신.
- **버튼 = 배경 처리**: `HomeWidgetBackgroundIntent.getBroadcast(timetracker://widget/<동작>?…)` → `home_widget` 배경 isolate에서 `widgetBackgroundCallback(uri)`:
  `done?id=` → `BlockRepo.markDone`(pending일 때만), `start?cat=` → `TimerRepo.start`(전환 포함), `stop` → `TimerRepo.stop`, `check?ch=&date=` → `MonthRepo.toggleCheck`(오늘 날짜만).
  처리 뒤 알림 재예약(`rescheduleAll`, 타이머 상시 알림 포함) → 인터랙티브 데이터 다시 저장 → 세 위젯 갱신 → 앱이 떠 있으면 포트로 화면 갱신. 주간·월간 그림 위젯은 앱을 열 때 갱신(설계 09-m6 한계와 같음).
- **경과 시간**: 위젯은 `Chronometer`(시작 시각 기준, `SystemClock.elapsedRealtime()`로 환산)로 흐르게 한다 — 갱신 없이도 초 단위.
- **잘못된 요청**: 없는 블록·카테고리·챌린지, 이미 확정된 목표, 오늘이 아닌 날짜는 무시.
- 시각은 처리 순간의 기기 시각, 논리적 날짜는 하루 시작 설정을 따른다.

## 3. 구조
```
lib/features/widgets/interactive_data.dart   InteractiveWidgetData + loadInteractiveData + toKeys
lib/services/widget_actions.dart             handleWidgetUri(db, notifier, uri, now), widgetBackgroundCallback
lib/services/home_widgets.dart               WidgetPort.publishInteractive, 갱신기에서 함께 호출
lib/main.dart                                HomeWidget.registerInteractivityCallback
android/.../TodayWidgetProvider.kt, TimerWidgetProvider.kt, ChallengeWidgetProvider.kt (+ WidgetSupport 버튼 도우미)
android/res/layout/widget_today.xml, widget_timer.xml, widget_challenge.xml, drawable/widget_bg·btn_*.xml, xml/widget_*_info.xml
AndroidManifest: 위젯 receiver 3개 + es.antonborri.home_widget.HomeWidgetBackgroundReceiver
```

## 4. 완료 기준
| ID | 기준 |
|---|---|
| C1 | analyze 0, 디버그 빌드(Kotlin·리소스) |
| C2 | 단위: 위젯 데이터(지금/다음 목표·합계·즐겨찾기·실행 중·챌린지 오늘 체크·연속일), 버튼 처리(했어요·시작·전환·멈추기·체크 토글·잘못된 요청 무시), 키 변환 / 공통 파일(main·home_widgets) 변경 → 전체 테스트 |
| C3 | 에뮬레이터: 세 위젯 추가·표시, 앱을 닫은 채 버튼(했어요·시작·멈추기·체크) → 위젯과 앱 데이터 반영, 경과 시간이 흐름 |
| C4 | 기획(04-feature-spec 상태)·요구사항·기능 명세 갱신 |
