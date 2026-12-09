# 문서 인덱스

## 기획 (planning/)
| 문서 | 내용 |
|---|---|
| [01-market-research.md](planning/01-market-research.md) | 경쟁 앱·다이어리 조사, 기능 매트릭스(Must/Nice), 차별화 |
| [02-diary-analysis.md](planning/02-diary-analysis.md) | 원본 종이 다이어리 페이지별 구조 분석 → 기능 매핑 |
| [03-product-concept.md](planning/03-product-concept.md) | 컨셉, 핵심 가치, 설계 원칙, 용어 정의 |
| [04-feature-spec.md](planning/04-feature-spec.md) | 전체 기능 명세 (ID·우선순위) |
| [05-screens-ia.md](planning/05-screens-ia.md) | 탭 구조, 화면 구성, 사용자 리추얼 흐름 |
| [06-notifications-widgets.md](planning/06-notifications-widgets.md) | 알림 종류·기본값, 위젯 사양 |
| [07-analytics.md](planning/07-analytics.md) | 지표 정의·계산식, 통계 화면 |
| [08-tech-roadmap.md](planning/08-tech-roadmap.md) | 기술 스택, 데이터 모델, 마일스톤 |
| [09-wireframes.html](planning/09-wireframes.html) | 화면 기획서 — 스타일 없는 와이어프레임, 화면·팝업·버튼 동작·흐름 (브라우저로 열기) |
| [10-design-concepts.html](planning/10-design-concepts.html) | 디자인 시안 3종(A 종이 잉크 / B 색면 시간표 / C 24시 다이얼) — 오늘 보기·Weekly·입력 시트 |
| [11-design-paper-ink-v2.html](planning/11-design-paper-ink-v2.html) | 종이 잉크 v2 — 벤치마킹(Tiimo·Daylio·다꾸 앱) 반영, 딱딱함 개선안 |
| [12-design-paper-ink-v3.html](planning/12-design-paper-ink-v3.html) | 종이 잉크 v3.2 — **확정 시안** (Pretendard·남색·민무늬, 오늘 보기, Weekly 라벨 블록, 새 카테고리 아이콘) |
| [13-design-guide.md](planning/13-design-guide.md) | **디자인 가이드** — 색·글꼴·모양 토큰, 목표/기록 블록 표현 규칙, 컴포넌트, 문구 |
| [assets/harukan-logo.webp](planning/assets/harukan-logo.webp) | **로고 확정본** (2026-12-02) — 앱 아이콘 원본 |

## 검증 기준 (spec/)
| 문서 | 내용 |
|---|---|
| [01-requirements.md](spec/01-requirements.md) | 요구사항 정의서 — 카테고리별 REQ-ID·우선순위·구현 상태·TC 연결 |
| [02-functional-spec.md](spec/02-functional-spec.md) | 기능 명세서 — Given/When/Then 테스트 케이스(TC-ID·방식 A/E/D/R/S·연결 테스트), 카테고리 ↔ 코드 대응표 |

## 설계 (design/)
| 문서 | 내용 |
|---|---|
| [01-architecture.md](design/01-architecture.md) | 스택, 폴더 구조, 시간 처리 원칙(논리적 날짜·주차), 테스트 전략 |
| [02-data-model.md](design/02-data-model.md) | Drift 스키마 (v1 전체 테이블·제약, v2 추가 컬럼, 삭제 정책) |
| [03-m0-setup.md](design/03-m0-setup.md) | M0 프로젝트 셋업 — 범위·함수 명세·완료 기준 |
| [04-m1-weekly.md](design/04-m1-weekly.md) | M1 다이어리 뼈대 + 주간(④⑤⑥) — 범위·화면 동작·스키마 v2·완료 기준 |
| [09-m6-widgets.md](design/09-m6-widgets.md) | M6 홈 화면 위젯(주간 타임테이블·월간 캘린더, Android) |
| [10-m7a-input-convenience.md](design/10-m7a-input-convenience.md) | M7-1 입력 편의(적용할 것 → 다음 날 할 일, 지난주 목표 복사, 지난달 피드백 참조, 챌린지 이월) |
| [11-m7b-stats.md](design/11-m7b-stats.md) | M7-2 통계 확장(낭비 원인 빈도·회고 추세) |
| [12-m7c-dark-mode.md](design/12-m7c-dark-mode.md) | M7-3 다크 모드 "밤 종이"(팔레트 전환, 설정 > 화면, 스키마 v4) |
| [13-m7d-feedback-style.md](design/13-m7d-feedback-style.md) | 피드백·입력칸 디자인 v3.4(줄 노트 칸, 질문 카드 + 도장, Daily 작성 점) |
| [14-m7e-interactive-widgets.md](design/14-m7e-interactive-widgets.md) | M7-4 인터랙티브 위젯(오늘·타이머·챌린지, 앱을 열지 않는 버튼) |
| [15-m7f-unrecorded.md](design/15-m7f-unrecorded.md) | M7-5 미기록 구간 빗금(F-T08) |
| [16-m7g-checkin.md](design/16-m7g-checkin.md) | M7-6 기록 체크인 알림(F-N10) |
| [17-m7h-weekly-summary-widget.md](design/17-m7h-weekly-summary-widget.md) | M7-7 주간 요약 위젯(F-WG06) |
| [design/18-m7i-app-lock.md](design/18-m7i-app-lock.md) | M7-8 앱 잠금 (F-S04) |
| [design/19-m7j-more-challenges.md](design/19-m7j-more-challenges.md) | M7-9 챌린지 4~5개 (F-M10 확장, 구 Q-19) |
| [design/20-p2-sync.md](design/20-p2-sync.md) | P2 기기 간 동기화 (F-S05, 구 Q-20) |
| [design/21-play-internal-test.md](design/21-play-internal-test.md) | 플레이 스토어 내부 테스트 배포 준비 (업로드 키 서명·AAB·스토어 자료) |
| [design/22-device-feedback-widgets-sync.md](design/22-device-feedback-widgets-sync.md) | 실기기 피드백: 오늘 타임라인 위젯(F-WG07)·주간 위젯 블록 이름·자동 동기화 30초 |
| [design/23-background-sync.md](design/23-background-sync.md) | 앱이 꺼져 있을 때 동기화: 체크인 알림 2분 전 동기화 + 30분 주기 동기화 (구 Q-21) |
| [design/24-security-review.md](design/24-security-review.md) | 앱 전체 보안 검토 반영: 동기화 입력 검증·알림 위조 신호·앱 잠금·복원·CSV·로그 |
| [design/25-review-decisions-security.md](design/25-review-decisions-security.md) | 보안 검토 결정 반영(구 Q-22~26): 백업 비밀번호 암호화·연결 끊기 권한 철회·받은 설정 범위·릴리스 서명 |
| [design/26-play-upload-script.md](design/26-play-upload-script.md) | Play Console 내부 테스트 업로드 스크립트: 점검·미리 보기·draft 업로드, 서비스 계정 설정 |
| [design/27-play-upload-shared.md](design/27-play-upload-shared.md) | 업로드 도구를 공용(전역 스킬 `play-upload`)으로: 앱별 `play-upload.json`, 패키지 대조 |
| [store/listing.md](store/listing.md) | 플레이 스토어 등록 자료 — 문안·앱 콘텐츠·데이터 보안 답안, 이미지(`store/images/`) |
| [store/data-deletion.html](store/data-deletion.html) | 데이터 삭제 방법 페이지 (Play 데이터 보안 "데이터 삭제 URL") |
| [store/privacy-policy.md](store/privacy-policy.md) | 개인정보처리방침 원본 → `python -I tool/gen_privacy.py`로 웹 HTML·앱 본문 생성 |
| [spec/03-real-device-checklist.md](spec/03-real-device-checklist.md) | 실기기 확인 체크리스트 (USB 없이 폰 2대: 동기화·스크롤·지문) |
| [08-m5-stats.md](design/08-m5-stats.md) | M5 통계 화면(요약·추세·분포·히트맵·목표 vs 기록·습관) |
| [07-m4-autofill.md](design/07-m4-autofill.md) | M4 페이지 간 자동 입력(주간 계획 → Weekly focus, 주 N시간 → 목표 시간) |
| [06-m3-notifications.md](design/06-m3-notifications.md) | M3 알림(반복·일정·챌린지·타이머·모아보기) + 백업·복원·CSV |
| [05-m2-monthly.md](design/05-m2-monthly.md) | M2 월간(①②③) — Focus board·Monthly focus·SMART·Calendar·Challenges·Monthly feedback |

## 검토 (review/) — 소통용, 완료 항목만 삭제(파일 유지)
| 문서 | 내용 |
|---|---|
| [open-questions.md](review/open-questions.md) | 결정·확인이 필요한 항목 |

## 규칙·스킬 (docs 외부)
- 규칙: [`.claude/rules/`](../.claude/rules/)
- 스킬: [`.claude/skills/`](../.claude/skills/)
