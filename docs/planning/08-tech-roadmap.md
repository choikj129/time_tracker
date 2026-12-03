# 08. 기술 방향 · 데이터 모델 · 로드맵

> 플랫폼: iOS·Android 모두 지원하는 구조. 본인 기기 **Android**를 먼저 개발·검증하고 iOS는 후순위 (결정 2026-11-30).
> 프레임워크: **Flutter** (결정 2026-11-30). 개발 PC는 Windows → Android는 로컬에서 빌드·테스트. iOS 빌드는 Mac 또는 클라우드 빌드(Codemagic 등)와 Apple 개발자 계정이 필요하므로 iOS 대응 시점에 결정.
> 백업: MVP는 로컬 + 수동 백업 파일, 클라우드 동기화는 P2 (결정 2026-11-30). 동기화 방식 = 구글 드라이브 앱 폴더 + 행 단위 합치기, 안드로이드 먼저 (결정 2026-12-02, 구 Q-20).

## 1. 기술 스택

| 항목 | 선택 | 이유 |
|---|---|---|
| 앱 프레임워크 | **Flutter** (확정) | iOS·Android 단일 코드, 커스텀 타임라인/그리드 렌더링 성능 우수 |
| 로컬 DB | Drift(SQLite) | 기간 집계 쿼리가 많아 관계형이 유리 |
| 상태관리 | Riverpod | |
| 알림 | flutter_local_notifications + 자체 재예약 스케줄러 | iOS 64개 제한 대응 |
| 위젯 | home_widget 패키지 + **iOS WidgetKit(Swift) / Android Glance(Kotlin) 네이티브** | 위젯은 어떤 프레임워크든 네이티브 필수 |
| 차트 | fl_chart | |
| 백업 | 로컬 파일(SQLite) → 내 저장장치에 저장(파일 저장 창, 사용자 지시 2026-12-02: 복원과 같은 "내 파일"로 통일) | 서버 없음 |
| 동기화 (F-S05, P2) | `google_sign_in` 7 + `googleapis` Drive v3 `appDataFolder`, 기기별 gzip JSON 스냅샷 + 행 단위 LWW 합치기 (설계 20) | 사용자 구글 계정·OAuth 클라이언트(무료) 필요, 우리 서버 없음 |

## 2. 데이터 모델 (개념)

```
Month (yyyy-mm)
 ├─ FocusBoardItem   { text, quadrant?: UI|IN|UN|NN, order }
 ├─ MonthlyGoal      { text, rank(1~5), isFocus(bool), sourceItemId?,
 │                     targetValue?, unit?, resultValue?, deadline? }   // 수치 목표
 ├─ TimePlan         { slots[], customSlot, place, startTime, endTime, dailyHours, weeklyHours }
 ├─ ActionPlan       { todos[{text, estMinutes?}], obstacles[] }
 ├─ SmartGoal        { text, parentGoal?(상위 목표), s, m, a, r, t (bool) }
 ├─ WeekPlanText     { weekIndex(1~5), text }
 ├─ Challenge        { title, order } ─ ChallengeCheck { date }
 ├─ CalendarNote     { date, text }
 └─ Feedback(scope=month)

Week (시작일 기준, monthId = 그 주 목요일이 속한 달, weekIndex 1~5)
 ├─ weeklyFocus, targetValue?, unit?, resultValue?, memo, freeMemo(회색 박스),
 │  targetFocusMinutes, wasteLimitMinutes(허용 낭비시간)
 ├─ TimeTrackerReview { focusNote, wasteReason, env, peakHour, person, medium, emotion,
 │                      fixEnv, fixTime, fixPerson, fixRemove, fixEmotion, nextWeekApply }
 └─ Feedback(scope=week)

Day (논리적 날짜, 하루 시작 04:00)
 ├─ TodoItem      { text, done, order, carriedFromId? }
 └─ DailyFeedback { observed, apply, gratitude }

Category    { name, color, icon, type: focus|waste|neutral, archived }   // 목표와 연결하지 않음
TimeBlock   { kind: plan(목표)|actual(기록), categoryId, title, startAt(UTC), endAt(UTC), note,
              tags[], recurrenceId?,
              planStatus?: pending|done|skipped|auto   // kind=plan만. done/auto면 연결된 actual 생성
              planBlockId?(기록→목표 연결) }
              // 규칙: kind=plan은 category.type=focus일 때만 허용
RunningTimer{ categoryId, startedAt }          // 단일 행, 프로세스 종료 후 복원용
Recurrence  { rule(daily|weekdays|weekly), until? }
Feedback    { scope: week|month, periodId, goalText, result,
              achieved(bool, 결과값≥목표값이면 자동), successPrinciple?, failCause?, fixAction?,
              q1Mark(O|△|X), q1Reflect, q1Next, q2Mark, q2Reflect, q2Next,
              q3Mark, q3Reflect, q3Next, freeNote }
Reminder    { type, page(①~⑥ 페이지 종류), targetId?(블록·챌린지 등 칸 단위),
              schedule(rule), time, enabled, message? }   // 알림은 항상 다이어리 페이지에 소속
Settings    { dayStartHour=4, weekStart=SUN, gridMinutes=60, autoConfirmPlan=true,
              lastEntryKind=plan|actual(최근 입력값, 목표/기록 기본값), ... }
```

설계 메모
- 계획과 실제는 **같은 TimeBlock 테이블, kind로 구분** → 겹침·비교 쿼리 단순화.
- 집계(일/주/월 합계)는 저장하지 않고 쿼리로 계산, 위젯용 스냅샷만 캐시.
- 자정을 넘는 블록(예: 23:30~01:00)은 하나로 저장, 표시 시 논리적 날짜 기준 분할.

## 3. 로드맵

| 단계 | 범위 | 완료 기준 |
|---|---|---|
| **M0 셋업** | 스택 확정, 프로젝트 생성, DB 스키마, 카테고리 기본값 | 빌드·실행 |
| **M1 다이어리 뼈대 + 주간** | 월/주차 페이지 구조·넘기기·목차, ④ Weekly(타임테이블 목표/기록·자동 확정, 체크리스트, 일 합계, 오늘 보기), 타이머·칠하기, 카테고리, ⑤ Daily feedback, ⑥ Time tracker·Weekly feedback | 다이어리 ④⑤⑥ 완전 대체 |
| **M2 월간** | ① Focus board·매트릭스·Monthly focus·SMART, ② Monthly feedback, ③ 캘린더·챌린지 | 다이어리 ①②③ 완전 대체 = 종이 다이어리 전체 대체 |
| **M3 알림** | 페이지 🔔 설정, 반복 작성 알림, 일정 알림(액션 버튼), 챌린지·시간 계획 알림, 알림 모아보기, 재예약 스케줄러, **백업·복원·CSV(F-S02)** (결정 2026-12-01, 구 Q-15) | 알림 P0 전부 + 데이터 지키기 |
| **M4 자동 계산 연결** | 페이지 간 자동 입력(목표·주간 계획·통계 카드), Time tracker 자동 계산 | 숫자 칸 수기 입력 없음 |
| **M5 통계** | 통계 보조 화면 P0 지표·차트 | 분석 P0 전부 |
| **M6 위젯** | 주간·월간 위젯 (Android Glance 먼저, iOS WidgetKit은 iOS 대응 시) | 위젯 P0 |
| **M7 확장(P1)** | (결정 2026-12-01, 구 Q-16) **먼저 실기기·에뮬레이터 확인 목록을 끝내고**, 다음 순서로: ① 입력 편의 — 적용할 것 → 다음 날 할 일(F-D03), 지난주 목표 복사·반복 템플릿(F-W08), 지난달 답변 참고(F-M12), 챌린지 이월(F-M13) ② 통계 — 낭비 원인 빈도·회고 추세(F-A07·A08) ③ 다크 모드(F-S03) ④ 인터랙티브 위젯(F-WG03~05). 나머지 P1은 그 뒤 **F-T08 미기록 빗금 → F-N10 기록 체크인 알림 → F-WG06 주간 요약 위젯 → F-S04 앱 잠금** 순서(결정 2026-12-02) — 2026-12-02 모두 완료(설계 15~18), 챌린지 4개 이상 = ③ [+ 챌린지 추가]로 그 달 최대 5개(결정 2026-12-02, 구 Q-19). Live Activity·WidgetKit은 iOS 대응 때 | 단계별 설계 문서의 완료 기준 |

MVP = M1~M6 (모든 P0).
