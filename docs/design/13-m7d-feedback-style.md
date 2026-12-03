# 설계 13. M7-3b — 피드백·입력칸 디자인 (v3.4)

> 근거: 사용자 의견 "입력칸·피드백 화면이 밋밋함"(2026-12-02) → 시안 [12-design-paper-ink-v3.html](../planning/12-design-paper-ink-v3.html) v3.4 승인(구 Q-18), 규칙 = [13-design-guide.md](../planning/13-design-guide.md) 6절. 검증: REQ-NF-08, TC-NF-14~16. 작성 2026-12-02.

## 1. 범위
| 대상 | 바뀌는 것 |
|---|---|
| `AutoSaveField` (모든 글 칸: Daily·Tracker·Weekly/Monthly feedback·Monthly focus·Weekly Memo 등) | 줄 노트 모양. 질문(label)은 칸 위, 아이콘 선택(`icon`). `filled` = 노란 메모지(`note`) |
| `FeedbackForm` (S-05·S-10) | 머리 요약 색 칸(`StatsCard` → 색 칸 4개), 목표 카드(목표·결과·달성률·진행 막대·[달성/미달성]·분기 질문), Q1~Q3 질문 카드 + O·△·X 도장 |
| Daily (S-03) | 날 카드 작성 점 3개, 오늘 꼬리표, 질문 아이콘 👀·✅·🙏 |
화면 구조·항목·저장 방식은 그대로(모양만).

## 2. 구현
- 줄: `CustomPaint`로 22px 간격 선을 글자 뒤에 그림. 글자 줄 높이 22px(`height: 22/14`)에 맞춤.
- 포커스는 `FocusNode`로 감지해 밑줄·바탕을 바꿈.
- 도장: `_Stamp`(30px 원) 세 개, `Semantics(selected, button)`.
- 수치 목표가 있으면 [달성/미달성]은 결과로 자동 선택(누를 수 없음), 없으면 눌러서 고름(기존 `achieved` 저장).
- 다크 모드는 토큰만 바뀌므로 같은 코드.

## 3. 완료 기준
| ID | 기준 |
|---|---|
| C1 | analyze 0 |
| C2 | 공통 위젯 변경 → 전체 테스트 + TC-NF-14~16 |
| C3 | 에뮬레이터 밝게·어둡게에서 Weekly feedback·Daily·Tracker 확인 |
| C4 | 디자인 가이드·요구사항·기능 명세 갱신 |
