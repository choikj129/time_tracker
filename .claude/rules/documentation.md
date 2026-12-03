# 규칙: 문서 작성·관리

- 모든 문서는 **한국어**로 작성한다. 코드 식별자·기술 용어는 영어 허용.
- 위치
  - 기획 문서: `docs/planning/` (번호 접두사 `NN-name.md`)
  - 설계 문서: `docs/design/` (번호 접두사 `NN-name.md`). 마일스톤 설계에는 **범위·완료 기준**을 반드시 포함 → [workflow.md](workflow.md)
  - 검토·확인 요청(소통용): `docs/review/open-questions.md` — 파일은 항상 유지, 완료 항목만 삭제 → [review-workflow.md](review-workflow.md)
  - 규칙: `.claude/rules/` · 스킬: `.claude/skills/<name>/SKILL.md`
  - 새 문서를 추가하면 [docs/README.md](../../docs/README.md) 인덱스에 한 줄 추가한다.
- 기능은 [04-feature-spec.md](../../docs/planning/04-feature-spec.md)의 **기능 ID(F-xxx)** 로 참조한다. 새 기능은 ID와 우선순위(P0/P1/P2)를 부여한 뒤 추가한다.
- 새 부가 기능(알림·타이머·위젯 등)을 기획할 때는 **어느 다이어리 페이지/칸에 붙는지**를 반드시 명시한다. 페이지에 붙일 수 없으면 보조 화면(통계·알림 모아보기·설정)에 둘 근거를 적는다.
- 원본 다이어리에 있는 항목은 삭제·생략하지 않는다(필수 충실성). 변경이 필요하면 review 문서로 먼저 제안한다.
- 결정이 바뀌면 관련 문서를 **모두** 갱신한다(스펙·데이터 모델·IA 간 불일치 금지).
- CLAUDE.md에는 개요·필수 지침·링크만 둔다. 상세 내용은 docs에 쓰고 링크로 연결한다.
- 날짜는 절대 날짜(YYYY-MM-DD)로 쓴다.
