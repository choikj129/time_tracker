# 하루칸 (Time Tracker)

> 앱 이름 **하루칸**(하루 + 칸), 풀 네임 "하루칸 - 타임트래커 다이어리" (결정 2026-12-02). 이름의 의미·소개·핵심 철학("시간을 효율적으로 쓰라고 강요하지 않고, 어떻게 쓰는지 알게 돕는다") → [03-product-concept.md](docs/planning/03-product-concept.md). 코드 패키지명(`app.timetracker.time_tracker`, `time_tracker`)은 그대로.

종이 타임트래커 다이어리를 그대로 디지털화하고, 그 위에 **알림·타이머·위젯·통계**를 덧붙인 개인용 다이어리 앱.
상태: **MVP(M0~M6) 개발 완료, 기기 확인 목록은 에뮬레이터로 확인 완료(남은 것: 실제 폰 스크롤 성능 TC-NF-08 — [기능 명세 4절](docs/spec/02-functional-spec.md)). M7-1 입력 편의·M7-2 통계·M7-3 다크 모드 완료([설계 10](docs/design/10-m7a-input-convenience.md)·[11](docs/design/11-m7b-stats.md)·[12](docs/design/12-m7c-dark-mode.md)). 피드백·입력칸 디자인 v3.4([설계 13](docs/design/13-m7d-feedback-style.md))·M7-4 인터랙티브 위젯([설계 14](docs/design/14-m7e-interactive-widgets.md)) 완료. M7 로드맵 4단계 + 남은 P1(F-T08 미기록 빗금·F-N10 체크인 알림·F-WG06 주간 요약 위젯·F-S04 앱 잠금, [설계 15~18](docs/design/)) 완료, 챌린지 4~5개([설계 19](docs/design/19-m7j-more-challenges.md), 구 Q-19)까지 **P1 전부 완료**. P2 기기 간 동기화(F-S05, [설계 20](docs/design/20-p2-sync.md)) 개발 완료 — 구글 OAuth 설정 후 실기기 확인 남음([체크리스트](docs/spec/03-real-device-checklist.md))** (출시 계획 없음 — 개인 사용 목적). 마일스톤 → [08-tech-roadmap.md](docs/planning/08-tech-roadmap.md)

## 핵심 컨셉 (모든 작업의 전제)
- **다이어리가 뼈대, 앱 기능은 덧붙임**: 화면 구성·이름 = 종이 다이어리 페이지(월간 ①②③ + 주간 ④⑤⑥ 반복). 페이지 이동 순서는 자유(월/주 캘린더 선택·스와이프), 시작 화면은 오늘 보기. 알림·타이머·자동 계산 등은 반드시 특정 페이지/칸에 붙여서 구현하고, 다이어리에 없는 독립 화면을 뼈대로 만들지 않는다(예외: 통계·알림 모아보기·설정 보조 화면) → [05-screens-ia.md](docs/planning/05-screens-ia.md)
- **다이어리 충실성**: 원본 다이어리의 모든 항목은 앱에 반드시 존재한다. 생략·변경은 먼저 검토 요청 → [02-diary-analysis.md](docs/planning/02-diary-analysis.md)
- **공식 작성법 존중**: 1시간 단위로 큼직하게 기록, 수치 목표, 달성/미달성 원인 분석 → [02-diary-analysis.md ⑦](docs/planning/02-diary-analysis.md)
- **목표/기록 입력**: 한 타임라인에 입력마다 [목표|기록] 선택(기본 = 최근 값), 목표는 빈 화살표·기록은 채운 화살표. 목표는 ✓ 한 번 또는 하루 경과 시 자동으로 기록 확정. 목표는 집중 카테고리만(낭비·일반은 기록 전용 입력). 데이터는 `plan` / `actual`.
- **시간과 목표는 별개**: 시간(집중/낭비/일반 카테고리 → 시간 달성률·낭비율)과 목표(수치 목표 → 목표 달성률)를 따로 계산한다. 카테고리는 사용자가 직접 구성.
- **사용자는 다이어리 설계자가 아니다**: 원본 의도를 묻지 말고 지면·작성법을 근거로 해석해 제안한다.
- **한 달 구조**: 월간(Focus board·Monthly focus·Monthly feedback·Calendar·Challenges) + 주간 반복(Weekly 타임테이블·Daily feedback·Time tracker·Weekly feedback).
- **기본값**: 하루 시작 04:00, 주 시작 일요일, 기록 단위 1시간 (설정 가능). 월을 걸친 주는 목요일이 속한 달의 주차.
- **디자인**: "종이 잉크" — Pretendard 하나, 기본색 남색 `#1F3A5F`, 민무늬 종이 배경, 기록=펜 실선+형광펜 바탕 / 목표=연필 점선. UI 작업 시 [13-design-guide.md](docs/planning/13-design-guide.md)를 따른다.
- **로컬 우선**: 서버 없이 오프라인 완전 동작. 알림은 로컬 알림.

용어·원칙 상세: [03-product-concept.md](docs/planning/03-product-concept.md)

## 작업 플로우 (필수) → [.claude/rules/workflow.md](.claude/rules/workflow.md)
- 단계: **기획(사용자 승인) → 설계(docs/design/ 문서화) → 개발 → 테스트/검증 → 보고**. 기획이 확립되면 메인 세션이 끝까지 진행하고, 정상이면 단계마다 승인을 받지 않는다. 중요·필수 결정이 생기면 멈추고 검토 요청.
- **기획 의도와 다르게 동작하는 문제는 묻지 않고 고친 뒤 보고**한다(의도가 문서로 정해지지 않았거나 기획 변경이 필요할 때만 묻는다).
- **코드는 개발 단계에서만 수정**한다. 개발은 설계 문서 기준. 재설계가 필요하면 설계로 돌아가고, 기획 변경이 필요하면 멈춘다.
- **검증은 [docs/spec/](docs/spec/)의 REQ·TC 기준, 바뀐 카테고리만**(대량·공통 파일·마일스톤 완료 시 전체). **보안도 바뀐 부분만, 기능 검증과 병렬로 `code-reviewer`가 검토**([workflow.md 7절](.claude/rules/workflow.md)). 화면 확인은 에뮬레이터 `time_tracker_api36`.
- 검증 실패 → 개발로 돌아가 수정 후 재검증, **최대 2회**. 실패 내용은 정리해 보고. 작업 끝에는 한 일을 간단히 요약 보고.
- **Git**: 작업 단위별 커밋, **푸시 전마다 개인정보·보안 점검 필수**(키·비밀번호·토큰·이메일·실데이터 DB 등) → [.claude/rules/git.md](.claude/rules/git.md)
- Subagent: 코드·설정 변경 검증마다 `code-reviewer`(보안, 병렬), 독립 검증이 더 필요하면 `verifier`, 여러 조사는 `researcher` 병렬 → 결과 취합 ([.claude/agents/](.claude/agents/)).

## 작업 지침
- 문서·커뮤니케이션은 한국어. 규칙: [.claude/rules/documentation.md](.claude/rules/documentation.md)
- 모호하거나 사용자 결정이 필요한 사항은 임의로 정하지 말고 [docs/review/open-questions.md](docs/review/open-questions.md)에 등록한다. 승인되면 문서에 반영 후 **완료 항목만 삭제**(파일은 유지). 규칙: [.claude/rules/review-workflow.md](.claude/rules/review-workflow.md) · 스킬: `/review-items`
- 기능은 기능 ID(`F-xxx`)로 참조하고, 구현 범위는 우선순위(P0 → P1 → P2)를 따른다.
- 결정이 바뀌면 관련 기획 문서를 모두 함께 갱신한다.
- 기술 스택: **Flutter + Drift(SQLite)**, 위젯은 네이티브(Android Glance / iOS WidgetKit). **Android 우선** 개발·검증, iOS는 후순위. 개발 PC는 Windows → [08-tech-roadmap.md](docs/planning/08-tech-roadmap.md)

## 문서 맵
| 필요할 때 | 문서 |
|---|---|
| 전체 목록 | [docs/README.md](docs/README.md) |
| 경쟁 제품·기능 근거 | [01-market-research.md](docs/planning/01-market-research.md) |
| 원본 다이어리 구조 | [02-diary-analysis.md](docs/planning/02-diary-analysis.md) |
| 기능 명세 (ID·우선순위) | [04-feature-spec.md](docs/planning/04-feature-spec.md) |
| 화면·내비게이션·흐름 | [05-screens-ia.md](docs/planning/05-screens-ia.md) |
| 화면 기획서(와이어프레임: 화면·팝업·버튼 동작) | [09-wireframes.html](docs/planning/09-wireframes.html) |
| 디자인 가이드(색·글꼴·블록 규칙) / 확정 시안 | [13-design-guide.md](docs/planning/13-design-guide.md) / [12-design-paper-ink-v3.html](docs/planning/12-design-paper-ink-v3.html) |
| 알림·위젯 | [06-notifications-widgets.md](docs/planning/06-notifications-widgets.md) |
| 지표·통계 계산식 | [07-analytics.md](docs/planning/07-analytics.md) |
| 스택·데이터 모델·로드맵 | [08-tech-roadmap.md](docs/planning/08-tech-roadmap.md) |
| 설계 문서 (아키텍처·DB·마일스톤 설계) | [docs/design/](docs/design/) |
| 검증 기준(요구사항·기능 명세 TC) — 변경 카테고리만 검증 | [docs/spec/](docs/spec/) · 규칙 [workflow.md 6절](.claude/rules/workflow.md) |
| 미결 사항 | [docs/review/open-questions.md](docs/review/open-questions.md) |
