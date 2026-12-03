# 설계 11. M7-2 — 통계 확장: 낭비 원인 빈도·회고 추세 (P1)

> 로드맵: [08-tech-roadmap.md](../planning/08-tech-roadmap.md) 3절 M7 ②. 근거: [04-feature-spec.md](../planning/04-feature-spec.md) F-A07·F-A08, [07-analytics.md](../planning/07-analytics.md) 화면 구성 7·8. 검증 기준: REQ-SS-04, TC-SS-11~14. 작성 2026-12-01.

## 1. 범위 (붙는 곳)
통계 보조 화면(S-11) — 다이어리 페이지 하나에 붙일 수 없는 기간 집계라 통계 화면에 둔다(05-screens-ia 예외).

| ID | 칸 | 내용 |
|---|---|---|
| F-A07 | "낭비 원인" (습관 아래) | 기간 안 **낭비 기록**의 원인 태그(`묶음:값`, 묶음 = 환경·사람·매개체·감정)별 **횟수**(태그가 붙은 블록 수)와 **시간**(기간과 겹친 분). 횟수 → 시간 순 상위 5개, 한 줄 "환경 · 집  4회 · 3시간". 없으면 "원인을 고른 낭비 기록이 없어요". 묶음 없는 옛 태그는 "기타" |
| F-A08 | "회고 추세" (낭비 원인 아래, 직접 기간 제외) | 추세와 같은 열(최근 12주 / 월 기간이면 12개월)마다 Weekly(또는 Monthly) feedback Q1~Q3의 O·△·X를 색 점으로: O = `pen` 채움, △ = `pencil` 채움, X = `red` 채움, 없음 = `rule` 테두리. 행 머리 Q1 시간·Q2 집중·Q3 방해, 열 머리는 추세와 같은 라벨. 열을 누르면 그 주 ⑥ Feedback / 그 달 ② Monthly FB |

## 2. 구조
```
lib/core/stats.dart            causeFrequency(infos, span, {top}) → [(group, value, count, minutes)]
lib/data/repos/stats_repo.dart StatsRaw.feedbacks (scope·periodKey → 행)
lib/features/stats/stats_state.dart  StatsView.causes, StatsView.reviews [(label, anchor, marks[3])]
lib/features/stats/charts.dart ReviewDots
lib/features/stats/stats_page.dart   두 칸
```
- 횟수 동률이면 시간이 긴 것, 그다음 묶음 순서(환경·사람·매개체·감정)·값 순.
- 회고 점은 저장값 'O'·'T'(△)·'X' 그대로.

## 3. 완료 기준
| ID | 기준 |
|---|---|
| C1 | analyze 0 |
| C2 | SS 카테고리 테스트(core/stats, app/stats) + 새 TC 통과 |
| C3 | 디버그 빌드, 에뮬레이터에서 두 칸 표시·열 탭 이동(E) |
| C4 | 기획(04-feature-spec 상태)·요구사항·기능 명세 갱신 |
