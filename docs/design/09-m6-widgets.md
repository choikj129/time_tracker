# 설계 09. M6 — 홈 화면 위젯 (Android)

> 로드맵: [08-tech-roadmap.md](../planning/08-tech-roadmap.md) 3절 M6 "위젯 P0". 근거: [06-notifications-widgets.md](../planning/06-notifications-widgets.md) 2절 F-WG01·F-WG02, [09-wireframes.html](../planning/09-wireframes.html) W-01·W-02. 작성 2026-12-01.

## 1. 범위
| ID | 위젯 | 크기 | 내용 | 탭 |
|---|---|---|---|---|
| F-WG01 | 주간 타임테이블 (W-01) | 4×4 | 머리: "12월 1주차 · 시간 달성률 90%" + Weekly focus. 7일 × 04~03시 미니 그리드(기록 = 카테고리 색 채움, 목표 = 테두리, 오늘 열 바탕, 지금 빨간 선), 아래 요일별 집중/낭비(h) | 요일 열 = 그날 오늘 보기, 머리 = ④ Weekly |
| F-WG02 | 월간 캘린더 (W-02) | 4×4 | 머리: "12월 · ★ 자소서 10개 4/10 · 시간 달성률 86%". S-08 Calendar와 같은 달력(칸 색 = 집중시간, • = 메모, 일정 제목 축약, 오늘 굵은 테두리) | 날짜 칸 = 그날 오늘 보기, 머리 = ③ Calendar |
P1 위젯(F-WG03~06)과 iOS는 제외(M7·iOS 대응 때).

## 2. 방식 (구현 결정)
- 06-notifications-widgets 기술 메모의 "앱이 비트맵으로 렌더링해 전달"을 따른다. 칸이 많은 그리드(7×24, 6×7)를 네이티브로 하나씩 그리지 않고, **Flutter가 위젯 그림을 PNG로 그리고**(`home_widget` `renderFlutterWidget`) 네이티브 위젯은 그 그림을 보여 준다. 그래서 Glance 대신 일반 `AppWidgetProvider`(RemoteViews, `HomeWidgetProvider` 상속)를 쓴다 — 디자인이 앱 화면과 똑같고 Kotlin 코드가 작다.
- 칸 탭: 그림 위에 투명한 칸(주간 = 요일 7칸, 월간 = 6줄 × 7칸)을 RemoteViews로 겹치고, 칸마다 `timetracker://` 주소로 앱을 연다. 각 칸의 날짜는 위젯 데이터(`weekly_dates`, `monthly_dates`, 쉼표 구분 yyyymmdd, 빈 칸은 빈 문자열)로 넘긴다.
- 주소 → 앱 이동: `timetracker://today/yyyymmdd`, `timetracker://weekly/yyyymmdd`, `timetracker://calendar/yyyymmdd` → 알림 탭과 같은 이동 경로(`notifyRouteProvider` payload `page:dateKey`).
- 갱신: 앱이 떠 있을 때 DB가 바뀌면(2초 모아 한 번), 앱 시작·복귀, 날짜가 바뀔 때 다시 그려 `updateWidget`. 앱이 꺼져 있으면 갱신하지 않는다(지금 선·오늘 표시는 앱을 열 때 맞춰짐 — 실기기 확인 목록).
- 그림 크기: 논리 320×320, 기기 배율(최대 2 — 비트맵 메모리 한도).
- **위젯 비율 (에뮬레이터 검증 2026-12-01)**: 4×4 칸은 정사각형이 아니어서 320×320 그림을 `fitXY`로 늘리면 글자가 세로로 길어졌다. Kotlin이 위젯 크기 옵션(세로 화면 기준 `MIN_WIDTH` × `MAX_HEIGHT`)으로 **세로/가로 비율**을 `weekly_aspect`·`monthly_aspect`에 저장하고(추가·크기 변경 때), 앱은 그림을 폭 320 × 높이 320×비율(0.6~1.8로 제한, 없으면 1)로 그린다. 그림의 세로 위치는 모두 높이에 비례(×높이/320)해서 투명 칸 weight와 계속 맞는다. 크기를 바꾼 뒤 그림 비율은 앱을 열 때 맞춰진다.
- 리뷰 반영: 월간 머리·빈 칸은 위젯 달의 1일(`monthly_month`)로 연다. 갱신은 한 번에 하나만. 월간 머리는 "12월 … 시간 달성률" 한 줄 + ★ 목표 줄(목표가 길어도 달성률이 잘리지 않게).

## 3. 구조
```
lib/features/widgets/widget_images.dart   WeeklyWidgetImage, MonthlyWidgetImage (순수 그리기, 데이터 클래스 입력)
lib/features/widgets/widget_data.dart     DB → 위젯 데이터(주·월) 계산
lib/services/home_widgets.dart            WidgetPort(실제: home_widget / 테스트: Fake), 갱신기(debounce), 주소 → payload
android/app/src/main/kotlin/.../WeeklyWidgetProvider.kt, MonthlyWidgetProvider.kt
android/app/src/main/res/layout/widget_weekly.xml, widget_monthly.xml, xml/widget_weekly_info.xml, widget_monthly_info.xml
AndroidManifest: receiver 2개 (주소는 `HomeWidgetLaunchIntent`가 MainActivity를 직접 지정해 여므로 별도 intent-filter는 두지 않음)
```

## 4. 완료 기준
| ID | 기준 |
|---|---|
| C1~C3 | analyze 0, 모든 테스트, 디버그 빌드(Kotlin·리소스 포함) |
| C4 | 단위·위젯: 위젯 데이터 계산(주 합계·달성률·Weekly focus, 월 ★ 목표·달성률·칸 날짜 42개), 그림 위젯이 머리·요일 합계·달력 칸을 그림, 주소 → payload 변환, 갱신기가 DB 변경 시 한 번 그리고 갱신(Fake) |
| C5 | 리뷰: 1절 내용·탭 동작, 매니페스트·리소스·Kotlin 일관성 |
| C6 | 실기기 확인 목록(위젯 추가·표시·칸 탭 이동·갱신) 정리 — 기기 없으면 미검증으로 보고 |

## 5. 실기기 확인 목록 (C6, 2026-12-01 미검증 — 연결된 기기 없음)
> 2026-12-01 에뮬레이터(`time_tracker_api36`)로 확인 완료 — 결과·고친 결함은 [기능 명세서 4절](../spec/02-functional-spec.md). 아래 목록은 실제 폰을 연결했을 때 다시 볼 기준으로 유지.
1. 위젯 목록에 "주간 타임테이블"·"월간 캘린더"가 보이고 4×4로 추가되는지, 앱을 열기 전엔 "앱을 한 번 열면 표시돼요".
2. 위젯을 여러 개 추가해도 사라지지 않는지(비트맵 크기). 앱을 열면 그림이 그려지고, 기록을 바꾸면 2초 안팎에 위젯이 바뀌는지.
3. 칸 탭: 주간 요일 열 → 그날 오늘 보기, 머리 → Weekly, 월간 날짜 → 그날 오늘 보기, 머리·빈 칸 → Calendar (앱 종료/백그라운드 상태 모두).
4. 위젯 크기를 바꿨을 때 그림과 투명 칸이 어긋나지 않는지(fitXY 늘림 정도).
5. 날짜가 바뀐 뒤 앱을 열면 오늘 열·지금 선이 맞는지(앱을 안 열면 갱신 안 됨 — 설계상 한계).
