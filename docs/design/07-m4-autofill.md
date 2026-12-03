# 설계 07. M4 — 페이지 간 자동 입력

> 로드맵: [08-tech-roadmap.md](../planning/08-tech-roadmap.md) 3절 M4 "숫자 칸 수기 입력 없음". 근거: [04-feature-spec.md](../planning/04-feature-spec.md) F-M05·F-M07b·F-W01·F-W06·F-W07·F-M08, [05-screens-ia.md](../planning/05-screens-ia.md) 2절. 작성 2026-12-01.

## 1. 이미 된 것 (M1~M3)
| 연결 | 위치 |
|---|---|
| Time tracker 사용 시간·달성률·낭비율 자동 계산, 유혹 시간대·매개체 추천 | S-04 (M1) |
| Weekly feedback 이번 주 목표 = Weekly focus, 결과값 = P-07 값, 주간 통계 카드 | S-05 (M1) |
| Monthly feedback 이번 달 목표 = ★ 집중 목표, 결과값, 월 통계 카드 | S-10 (M2) |
| 오늘 보기 집중 목표 줄 (★ 목표·결과/목표값) | S-01 (M2) |
| 방해요소 → 낭비 원인 후보·"발생 이유" 추천, 해결 방안 → 다음 주 Memo | P-02·S-04 (M1·M2) |
| Step 5 시간대 → 시간 계획 알림 | M3 |

## 2. M4 범위
| 연결 | 규칙 |
|---|---|
| **주간 계획 → Weekly focus 기본값** (F-M07b, F-W01) | 그 주가 속한 달(목요일 규칙)·주차의 `week_plan_texts` 문구. `weeks.weekly_focus`가 비어 있을 때만 쓰고, 화면에 "월간 주간 계획에서" 표시. Weekly focus 시트를 열면 그 문구가 미리 채워짐(저장해야 그 주 값이 됨) |
| **주 N시간 → 주간 목표 집중 시간 기본값** (F-M05, F-W06) | `weeks.target_focus_minutes`가 비어 있으면 그 달 `months.weekly_minutes`, 그것도 없으면 `daily_minutes × 7`. Time tracker 목표 시간 옆에 "월간 계획" 표시, 수정하면 그 주 값으로 저장 |
| 같은 기본값을 쓰는 곳 | 오늘 보기 "이번 주 집중", Weekly focus 카드, Weekly feedback 이번 주 목표, Time tracker·Weekly feedback·월 통계 카드의 시간 달성률 |

허용 낭비 시간은 다이어리·기획에 기본값 출처가 없어 직접 입력(그대로).

## 3. 구조
- `core/autofill.dart`: `defaultWeeklyTarget(weekly, daily)` 순수 함수.
- `features/diary/week_defaults.dart`: `weekDefaultsProvider(weekKey)` → `(focus, focusFromPlan, targetMinutes, targetFromMonth)`.
- 월 통계(`monthStatsProvider`)의 주별 목표도 같은 함수로.

## 4. 완료 기준
| ID | 기준 |
|---|---|
| C1~C3 | analyze 0, 모든 테스트 통과, 디버그 빌드 |
| C4 | 단위: 기본 목표 시간(주 우선·매일×7·없음) |
| C5 | 위젯: 월간 주간 계획 적기 → 그 주 Weekly·오늘 보기·Weekly feedback에 표시(저장 전) → 시트 저장 후 그 주 값. Step 5 일주일 12시간 → Time tracker 목표 12시간·달성률, 주 값을 고치면 그 값 |
| C6 | 리뷰: 2절 모든 곳이 같은 기본값을 쓰는지 |

검증: 범위가 작아 메인 세션 실행 + code-reviewer 1회.
