# 설계 10. M7-1 — 입력 편의 (P1)

> 로드맵: [08-tech-roadmap.md](../planning/08-tech-roadmap.md) 3절 M7 ①(결정 2026-12-01, 구 Q-16). 근거: [04-feature-spec.md](../planning/04-feature-spec.md) F-D03·F-W08·F-M12·F-M13. 검증 기준: [01-requirements](../spec/01-requirements.md) REQ-DF-03·REQ-WK-04·REQ-MF-06·REQ-CH-02, [02-functional-spec](../spec/02-functional-spec.md) 해당 TC. 작성 2026-12-01.

## 1. 범위 (어느 페이지·칸에 붙는가)
| ID | 기능 | 붙는 곳 | 동작 |
|---|---|---|---|
| F-D03 | 적용할 것 → 다음 날 할 일 | ⑤ Daily feedback, 각 날 카드의 "적용할 것" 칸 아래 [내일 할 일로] | "적용할 것"의 줄마다(빈 줄 제외) 다음 날 할 일 하나. 다음 날에 같은 글자의 할 일이 이미 있으면 그 줄은 건너뜀. 안내 "내일 할 일에 N개 넣었어요"(모두 있으면 "이미 내일 할 일에 있어요") |
| F-W08 | 지난주 목표 복사 | ④ Weekly, "타임테이블" 머리줄 복사 아이콘(툴팁 "지난주 목표 복사") | 지난주(이 주 시작 − 7일 ~ 이 주 시작) 범위에서 **시작한** 목표 블록 중 반복 회차가 아니고 보관되지 않은 카테고리의 것을 7일 뒤 같은 시각(벽시계 기준)에 `pending` 목표로 만든다. 이름·메모는 그대로, 상태·기록 연결·블록 알림은 복사하지 않음(카테고리 기본 알림은 그대로 적용). 이미 목표가 있는 시간과 겹치면 건너뜀. 먼저 확인 창 "지난주 목표 N개를 이번 주로 복사할까요? 겹치는 시간은 건너뛰어요" → 안내 "목표 N개를 복사했어요"(+ " (겹친 M개는 건너뜀)"). 복사할 것이 없으면 "지난주에 복사할 목표가 없어요". "반복 블록 템플릿"은 기존 반복 목표(F-T12)가 맡는다 |
| F-M12 | 지난달 피드백 참조 | ① Monthly focus 맨 위(Step 3 위) 카드 "지난달 피드백 — 다음 달은?" | 지난달 Monthly feedback의 Q1~Q3 "다음 달은?" 답과 "목표를 채울 액션은?"(미달성)·"성공 원칙"(달성) 중 적힌 것만 줄마다 보여 준다. 하나도 없으면 카드를 숨긴다. 읽기 전용 |
| F-M13 | 챌린지 이월 | ③ Challenges 맨 위, 빈 칸이 있고 지난달 챌린지가 있을 때 [지난달 챌린지 가져오기] | 지난달 챌린지 제목 중 이번 달에 같은 제목이 없는 것을 순서대로, 빈 칸(3칸 기준) 수만큼 이번 달 챌린지로 만든다(체크는 가져오지 않음). 안내 "챌린지 N개를 가져왔어요" |

제외: 앱 잠금·다크 모드·통계 등 M7 ②~④, iOS.

## 2. 구조
```
lib/data/repos/todo_repo.dart     addLines(dateKey, text) → (added, skipped)   (F-D03)
lib/data/repos/block_repo.dart    copyPlansFromPrevWeek(weekStart, dayStartHour, now, {dryRun}) → (created, skipped)   (F-W08)
lib/data/repos/month_repo.dart    carryChallenges(fromMk, toMk, slots) → int   (F-M13)
lib/core/month.dart               prevMonthKey(mk)
lib/features/diary/daily_feedback/daily_feedback_page.dart   [내일 할 일로]
lib/features/diary/weekly/weekly_page.dart                   복사 아이콘 + 확인 창
lib/features/diary/monthly/monthly_focus_page.dart           지난달 피드백 카드 (monthFeedbackProvider(prevMonthKey))
lib/features/diary/monthly/challenges_page.dart              [지난달 챌린지 가져오기]
```
- 복사 시각: 지난주 블록의 시작·끝을 로컬 날짜 + 7일, 같은 시·분으로(`DateTime(y, m, d + 7, h, min)`) — 서머타임이 있는 시간대에서도 벽시계 시각 유지.
- 겹침 판정: `conflicts('plan', span)` (반복 생성과 같은 규칙, 5.17절).
- 지난달 키: `prevMonthKey(202601) = 202512`.

## 3. 완료 기준
| ID | 기준 |
|---|---|
| C1 | `flutter analyze` 0 |
| C2 | 변경 카테고리(DF·TO·WK·RP·MF·CH) 테스트 + 새 TC 자동 테스트 통과, 그리고 공통 파일(core/month) 변경이라 전체 테스트 |
| C3 | 디버그 빌드, 에뮬레이터에서 네 기능 화면 동작 확인(E) |
| C4 | 기획 문서(04-feature-spec 상태)·요구사항·기능 명세 갱신 |
