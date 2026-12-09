# 기능 명세서 (테스트 케이스)

> 작성 2026-12-01. [01-requirements.md](01-requirements.md)의 요구사항(REQ)을 **확인 가능한 테스트 케이스(TC)** 로 풀어 쓴 문서다. 검증은 이 문서의 TC를 기준으로 하고, 범위는 1.3절 대응표로 고른다(규칙: [workflow.md](../../.claude/rules/workflow.md) 6절).

## 1. 읽는 법

### 1.1 TC 형식 (JUnit처럼 Given / When / Then)
| 열 | 뜻 |
|---|---|
| TC | `TC-<카테고리>-<번호>` — 번호는 재사용하지 않는다 |
| Given | 전제 상태(데이터·설정·시각) |
| When | 동작 |
| Then | 기대 결과(하나라도 다르면 실패) |
| 방식 | **A** = 자동 테스트(`flutter test`) · **E** = 에뮬레이터 `time_tracker_api36`에서 직접 확인 · **D** = 실기기만 가능 · **R** = 코드 리뷰(code-reviewer) · **S** = 정적 검사·빌드 명령 |
| 테스트 | A의 연결 테스트 `파일 › 테스트 이름`(파일은 `test/` 기준, `_test.dart` 생략). 비어 있으면 자동화 안 됨 — 보강 대상 |

### 1.2 공통 전제
- 자동 테스트: 메모리 DB, 고정 시각(대부분 2026-12-01(화) 13:30, 12월 1주차 = 11/29~12/05), Fake 알림·위젯 포트.
- 에뮬레이터: AVD `time_tracker_api36`(API 36, Pixel 7), 디버그 APK 설치. 시각을 바꿔야 하는 TC는 기기 날짜를 바꾸거나 해당 시각까지 기다린다.

### 1.3 카테고리 ↔ 코드 ↔ 테스트 대응표 (검증 범위 선택용)
바뀐 파일이 속한 행의 카테고리 TC를 검증한다. 한 파일이 여러 행에 걸리면 모두 포함.

| 카테고리 | 코드 경로 | 자동 테스트 파일 |
|---|---|---|
| CM | `lib/core/time/*`, `lib/core/blocks/layout.dart`, `lib/core/format.dart` | core/day_boundary, core/week_of_month, core/blocks(범위), app/block_sheet_time |
| DB | `lib/data/db/*`, `lib/data/repos/*`(제약·삭제) | data/database, data/database_constraints, data/migration, data/m3(v2→v3) |
| ON | `lib/features/onboarding/*` | app/shell(첫 실행), app/notify(첫 실행 3단계) |
| NV | `lib/app/shell.dart`, `lib/features/diary/diary_page.dart`, `diary_state.dart` | app/shell, app/monthly(전환) |
| TD | `lib/features/diary/today/*`, `widgets/time_views.dart`, `lib/core/blocks/gaps.dart` | app/shell, app/monthly(★ 목표 줄) |
| WK | `lib/features/diary/weekly/*`, `widgets/time_views.dart`, `lib/data/repos/week_repo.dart` | app/shell(Weekly), data/repos(주) |
| BS | `lib/features/diary/widgets/block_sheet.dart`, `lib/core/blocks/overlap.dart`, `lib/data/repos/block_repo.dart` | app/shell, app/block_sheet_time, core/blocks(겹침), data/repos(블록), data/repos_extra(수정·분할) |
| PC | `lib/core/blocks/auto_confirm.dart`, `block_repo.dart`(확정) | core/blocks(자동 확정), data/repos(했어요·자동 확정), data/repos_extra(자동 확정 보강) |
| RP | `lib/core/recurrence.dart`, `block_repo.dart`(반복) | core/blocks(반복), data/repos(반복), data/repos_extra(반복 겹침) |
| TM | `lib/data/repos/timer_repo.dart`, `lib/features/timer/*` | data/repos(타이머), data/repos_extra(타이머 보강), app/shell(빠른 시작), app/notify(타이머) |
| TO | `lib/data/repos/todo_repo.dart`, `widgets/todo_list.dart` | data/repos(할 일) |
| DF | `lib/features/diary/daily_feedback/*`, `daily_feedback_repo.dart`, `widgets/feedback_form.dart` | app/shell(Daily·Tracker·Feedback), data/repos(피드백) |
| TT | `lib/features/diary/tracker/*`, `lib/core/blocks/totals.dart` | app/shell, core/blocks(합계), app/autofill |
| WF | `lib/features/diary/weekly_feedback/*`, `widgets/feedback_form.dart`, `widgets/numeric_goal_sheet.dart` | app/shell, data/repos(피드백) |
| FB | `lib/features/diary/monthly/focus_board_page.dart`, `month_repo.dart` | app/monthly, data/month_repo |
| MF | `monthly/monthly_focus_page.dart`, `goal_sheet.dart`, `lib/core/month.dart`(SMART) | app/monthly, data/month_repo, core/month |
| CA | `monthly/calendar_page.dart`, `lib/core/month.dart`(격자) | app/monthly, core/month, data/month_repo |
| CH | `monthly/challenges_page.dart`, `lib/core/month.dart`(연속일) | app/monthly, core/month, data/month_repo |
| MB | `monthly/monthly_feedback_page.dart` | app/monthly |
| (M7-1) | DF·WK·MF·CH 위 행 + `todo_repo`·`block_repo`(복사)·`month_repo`(이월) | data/m7, app/m7 |
| AF | `lib/core/autofill.dart`, `lib/features/diary/week_defaults.dart` | app/autofill |
| CT | `lib/features/categories/*`, `category_repo.dart`, `lib/core/category_icons.dart` | data/repos(카테고리), core/blocks(아이콘) |
| ST | `lib/features/settings/*`, `settings_repo.dart`, `lib/app/app_lock.dart`, `lib/services/app_auth.dart` | data/database_constraints(설정 범위), app/dark, app/app_lock |
| NT | `lib/core/notify/*`, `lib/services/{notifier,notify_actions,scheduler}.dart`, `lib/features/notifications/*`, `reminder_repo.dart`, `AndroidManifest.xml`(알림) | core/notify_plan, app/notify, data/m3(알림 저장소) |
| BK | `lib/services/{backup,data_actions}.dart` | data/m3(백업·복원·CSV) |
| SY | `lib/services/sync/*`, `lib/data/db/sync_schema.dart`, `lib/features/settings/sync_section.dart` | data/sync, app/sync |
| SS | `lib/core/stats.dart`, `lib/data/repos/stats_repo.dart`, `lib/features/stats/*` | core/stats, app/stats |
| HW | `lib/features/widgets/*`, `lib/services/home_widgets.dart`, `lib/services/widget_actions.dart`, `widget_repo.dart`, `android/.../*Widget*.kt`, `res/layout/widget_*`, `res/xml/widget_*` | app/home_widgets |
| SC | `lib/services/sync/{sync_engine,sync_service,remote,google_auth}.dart`, `lib/services/{backup,backup_crypto,data_actions,app_auth,notify_actions,log}.dart`, `lib/features/settings/backup_password_dialog.dart`, `android/app/build.gradle.kts`(서명), `lib/main.dart`(알림 응답), `home_widgets.dart`(날짜) | data/security |
| RL | `play-upload.json`, 전역 스킬 `~/.claude/skills/play-upload/scripts/play_upload.py`(저장소 밖, 설계 27) | `python ~/.claude/skills/play-upload/scripts/test_play_upload.py` + 미리 보기(TC-RL-05) |
| NF | `lib/app/theme/*`(다크 포함), `lib/app/widgets/*`, `pubspec.yaml`, `assets/fonts/*`, `android/` 빌드 설정 | app/font + 정적 검사·빌드 |

**공통 파일**(`lib/data/providers.dart`, `lib/data/db/tables.dart`·스키마, `lib/app/app.dart`, `lib/main.dart`, `pubspec.yaml` 의존성)을 바꾸면 전체 검증 대상이다(workflow 6절).

## 2. 테스트 케이스

### CM 공통 시간 규칙
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-CM-01 | 하루 시작 04시 | 03:59의 논리적 날짜 | 전날 | A | core/day_boundary › 03:59는 전날 |
| TC-CM-02 | 하루 시작 04시 | 04:00 | 그날 | A | core/day_boundary › 04:00은 그날 |
| TC-CM-03 | 하루 시작 0시 / 23시 | 00:30 / 23:30·22:59 | 그날 / 그날·전날 | A | core/day_boundary › 하루 시작 0시면…, 하루 시작 23시… |
| TC-CM-04 | 하루 시작 04시 | 1일 02시, 1월 1일 03시, 윤년 3월 1일 01시 | 전달 말일, 전년 12/31, 2월 29일 | A | core/day_boundary › 월 경계·연 경계·윤년 |
| TC-CM-05 | UTC 시각 입력 | 논리적 날짜·dateKey 계산 | 로컬 날짜 기준 | A | core/day_boundary › UTC 입력은…, dateKeyOf는 UTC… |
| TC-CM-06 | – | dateKey ↔ 날짜, monthKey | 왕복 일치 | A | core/day_boundary › dateKeyOf / dateFromKey 왕복, monthKeyOf |
| TC-CM-07 | 주 시작 일요일 | 2026-12-03(목)·일·토 | 주 시작 2026-11-29 | A | core/week_of_month › weekStartOf 3건 |
| TC-CM-08 | 주 시작 일요일 | 11/29~12/05 주 | 2026년 12월 1주차 | A | core/week_of_month › 2026-11-29 ~ 12-05 주… |
| TC-CM-09 | 주 시작 일요일 | 12/27~1/2 주(목 12/31), 1/31~2/6 주(목 2/4) | 12월 5주차, 2월 1주차 | A | core/week_of_month › 2026-12-27…, 2027-01-31… |
| TC-CM-10 | 주 시작 일요일 | 연말 2027-12-26 주, 11/1 주 | 12월 5주차, 11월 1주차 | A | core/week_of_month › 연말 걸침, 2026-11-01… |
| TC-CM-11 | 주 시작 월요일 | 2026-12-31(목), 일요일, 2027-01-03 | 주 시작 12/28·12월 5주차, 일요일은 마지막 날 | A | core/week_of_month › 주 시작 월요일 그룹 |
| TC-CM-12 | 주 시작 수요일 | 2026-12-01(화) | 주 시작 11/25 | A | core/week_of_month › 주 시작 수요일 |
| TC-CM-13 | – | 한 달의 주 목록(목요일 규칙) | 2026-12 = 5주(11/29~12/27 시작), 2027-02 = 4주, 2027-01은 1/3 주부터 | A | core/month › weeksOfMonth 그룹 |
| TC-CM-14 | 하루 시작 04시 | 하루·주 범위 | 04:00 ~ 다음 날 04:00, 시작일 04시 ~ 7일 뒤 04시 | A | core/blocks › 논리적 하루…, 주 범위… |
| TC-CM-15 | 블록 23:00~05:00 | 그날 배치 | 그날 범위로 잘려 보임 | A | core/blocks › 하루 경계를 넘는 블록은… |
| TC-CM-16 | – | 하루 시작 기준 분 | 04:00 = 0분 | A | core/blocks › 하루 시작 기준 분 |
| TC-CM-17 | 기기 시간대 서울 | 블록 저장 후 다시 읽기 | DB는 UTC ms, 화면은 로컬 시각 | E | – |
| TC-CM-18 | 기록 단위 60·30·10분 | 임의 시각 맞춤 | 단위로 내림/올림 | A | core/blocks › 기록 단위 맞춤 |

### DB 데이터
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-DB-01 | 새 설치 | 앱 실행 | 설계 02의 모든 테이블, 설정 1행, 카테고리 0개 | A | data/database › 모든 테이블이 생성된다, settings 기본 행…, 카테고리 기본값은 없다 |
| TC-DB-02 | – | 끝 ≤ 시작 블록 저장 | 거부 | A | data/database › 끝 시각이 시작 이전인 블록은 거부 |
| TC-DB-03 | – | 없는 카테고리 참조 | 거부(외래 키) | A | data/database › 없는 카테고리를 참조하면 거부 |
| TC-DB-04 | – | 잘못된 카테고리 type, 기록에 plan_status | 거부 | A | data/database › 잘못된 카테고리 type…; database_constraints › 기록(actual)에는 plan_status… |
| TC-DB-05 | – | settings·running_timer 두 번째 행 | 거부(한 행만) | A | database_constraints › settings는 한 행만, running_timer는 한 행만 |
| TC-DB-06 | – | grid_minutes 15, day_start_hour 24 | 거부 | A | database_constraints › settings 범위 CHECK |
| TC-DB-07 | – | 카테고리 이름 21자, 챌린지 제목 41자 | 거부 | A | database_constraints › 이름 길이…, 챌린지 제목 길이… |
| TC-DB-08 | 기록·타이머가 목표에 연결 | 목표 삭제 | 기록 유지, plan_block_id = null | A | database_constraints › 목표를 지우면… |
| TC-DB-09 | 반복 블록 / 월 목표 원본 / 이월 할 일 | 반복 규칙·Focus board 항목·원래 할 일 삭제 | 연결 컬럼만 null | A | database_constraints › 반복 규칙을…, Focus board 항목을…, 원래 할 일을… |
| TC-DB-10 | 체크가 있는 챌린지 | 챌린지 삭제 | 체크도 삭제 | A | database_constraints › 챌린지를 지우면… |
| TC-DB-11 | 기록이 있는 카테고리 | 삭제 | 거부(보관만) | A | database_constraints › 기록이 있는 카테고리는… |
| TC-DB-12 | weeks 행 없음 | Time tracker 회고 저장 / 피드백 두 번 저장 | 저장됨 / (scope, period_key)당 한 행 | A | database_constraints › weeks 행 없이도…; database › 주간·월간 피드백은… |
| TC-DB-13 | v1 DB 파일 | v3 앱으로 열기 | v2·v3 컬럼 추가, 데이터 유지 | A | data/migration › v1 DB를 열면… |
| TC-DB-14 | v2 DB(알림 있음) | v3로 열기 | 알림 유지, 새 type(event·morning) 허용 | A | data/m3 › v2 → v3… |

### ON 첫 실행
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-ON-01 | 새 설치 | 추천 카테고리 고르기 → 다음 | 고른 것만 생성, 즐겨찾기 최대 4개 | A | app/shell › 첫 실행: 카테고리 고르기 → …; data/repos › 첫 실행 추천으로 만들기… |
| TC-ON-02 | 1단계 | 아무것도 안 고름 / 직접 추가 | 다음 비활성 / 추가한 이름 생성 | E | – |
| TC-ON-03 | 2단계 | 하루 시작·주 시작·단위·자동 확정 정하고 시작 | 설정 저장, 오늘 보기 | A | app/shell › 첫 실행… |
| TC-ON-04 | 3단계 | 알림 일부만 고르고 시작 | 고른 알림만 켜짐, 권한 요청, 예약 | A | app/notify › 첫 실행 3단계… |
| TC-ON-05 | 권한 거부 | 시작 | 시작 완료, 알림 모아보기에 권한 상태 | E | – |

### NV 다이어리 셸·이동
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-NV-01 | 주간 모드 | 탭 표시 | 오늘·Weekly·Daily·Tracker·Feedback | A | app/shell › Weekly 합계 행 + 주 이동 + 탭 이동 |
| TC-NV-02 | – | [주간\|월간] 전환 | 월간 5탭(Focus board·Monthly focus·Calendar·Challenges·Monthly FB), 다시 주간 | A | app/monthly › 주간 ↔ 월간 전환, 월 이동 |
| TC-NV-03 | 월간 | ◀▶ | 달 이동 | A | app/monthly › 주간 ↔ 월간 전환, 월 이동 |
| TC-NV-04 | 앱 시작 | – | 오늘 보기가 첫 화면 | A | app/shell › 첫 실행… |
| TC-NV-05 | 주간 | ◀▶ | 주 이동, 헤더 N월 N주차 | A | app/shell › Weekly 합계 행 + 주 이동… |
| TC-NV-06 | 주간 | 좌우 스와이프 | 옆 탭 | E | – |
| TC-NV-07 | – | 헤더 날짜 → P-01 캘린더에서 날짜 고르기 | 그날·그 주로 이동 | E | – |
| TC-NV-08 | 다른 날 보는 중 | [오늘] | 오늘로 복귀 | E | – |
| TC-NV-09 | Daily feedback 작성 | 탭 보기 | 해당 탭 ✓ | E | – |
| TC-NV-11 | Daily 칸에 입력 중 | 다른 탭으로 갔다가 돌아옴 | 키보드가 뜨지 않음, 입력은 저장됨 | A+E | app/shell › 탭을 넘기면 입력 커서를 놓아… |
| TC-NV-10 | 오늘 보기를 연 채 04:00 경과 | 시각 변경 | 새 오늘로 따라감 | A | app/shell › 날짜가 바뀌면 오늘 보기가… |

### TD 오늘 보기
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-TD-01 | 기록 있음 | 오늘 보기 | 날짜·주차, 집중/낭비 합계 | A | app/shell › 빠른 시작 → … |
| TC-TD-02 | ★ 목표 수치 있음 | 오늘 보기 | ★ 줄(결과/목표값·막대) | A | app/monthly › 목표 고르기 → 첫 목표 ★ → 오늘 보기에 집중 목표 줄 |
| TC-TD-03 | 월 목표 없음 | "이번 달 목표 세우기" 탭 | 월간 Focus board | A | app/monthly › 목표가 없으면… |
| TC-TD-04 | 빈 타임라인 | 빈칸 탭 → 목표 적기 | 점선 블록 표시 | A | app/shell › 타임라인 빈칸 탭… |
| TC-TD-05 | 목표·기록 겹침 | 배치 | 좌/우 분할, 아니면 전체 폭 | A | core/blocks › 목표·기록이 겹치면 좌/우… |
| TC-TD-06 | 필터 목표만/기록만 | 배치 | 해당 종류만, 겹침 분할 없음 | A | core/blocks › 필터: 목표만이면… |
| TC-TD-07 | 타이머 실행 중 | 오늘 보기 | 실행 중 블록·지금 빨간 선 | E | – |
| TC-TD-08 | 끝난 미확인 목표 | 확인 띠 [했어요] | 기록 생성, 띠에서 사라짐 | A | app/shell › 지난 목표: 확인 띠에서 했어요… |
| TC-TD-09 | 즐겨찾기 카테고리 | 빠른 시작 한 번 탭 | 타이머 시작 | A | app/shell › 빠른 시작 → 타이머 바… |
| TC-TD-10 | 오늘 할 일·피드백 | 오늘 보기 | 할 일 목록, Daily feedback 바로가기 | E | – |
| TC-TD-11 | 13:30, 기록 09–11·11:05–12, 실행 중 타이머 13:00~, 목표 15–16 | unrecordedGaps | 오늘: 04–09, 12–13 (11:00–11:05 5분 틈은 제외, 지금 이후·목표만 있는 미래 없음) / 지난 날: 하루 끝 03:59까지 / 미래 날: 없음 | A | core/gaps › 미기록 구간 |
| TC-TD-12 | 오늘 보기·Weekly | 화면 / 필터 목표만 | 빗금 칸 표시 / 숨김 | A+E | app/gaps › 빗금 표시 |

### WK ④ Weekly
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-WK-01 | – | Weekly focus 입력(수치 목표 시트) | 저장, 결과 표시 | E | – |
| TC-WK-02 | – | Memo 입력 | 자동 저장 | E | – |
| TC-WK-03 | 요일별 할 일 | 요약 탭 | 펼쳐서 편집 | E | – |
| TC-WK-04 | 기록·목표 | 그리드 | 기록 = 채움, 목표 = 테두리, 오늘 열 강조 | E | – |
| TC-WK-05 | 그리드 | 빈칸 탭·길게 끌기 / 블록 탭 | 해당 시간으로 시트 / 편집 시트 | E | – |
| TC-WK-06 | – | 요일 머리 탭 | 그날 오늘 보기 | E | – |
| TC-WK-08 | 지난주 목표 2개(하나는 이번 주 목표와 겹침)·반복 회차 1개·지난주 기록 1개 | 지난주 목표 복사 | 겹치지 않는 1개만 7일 뒤 같은 시각 pending으로, 반복 회차·기록·상태는 복사 안 함, (1, 1) | A | data/m7 › 지난주 목표 복사 |
| TC-WK-09 | 보관된 카테고리의 지난주 목표 | 복사 | 건너뜀(목록에 안 셈) | A | data/m7 › 지난주 목표 복사 |
| TC-WK-10 | Weekly | 복사 아이콘 → 확인 창 → [복사] | 이번 주 그리드에 목표 표시, 안내 "목표 N개를 복사했어요" / 없으면 "지난주에 복사할 목표가 없어요" | A+E | app/m7 › Weekly 지난주 목표 복사 |
| TC-WK-11 | 일반 카테고리(휴식·수면) 2시간 기록 | Weekly | 블록 안에 이름이 회색(`sub`)으로 보인다 | A+E | app/fix_device › 일반 기록 이름 |
| TC-WK-07 | 기록 | 합계 행 | 요일별 집중·낭비·목표 합계 | A | app/shell › Weekly 합계 행…; core/blocks › 집중·낭비·목표 집중… |

### BS 입력 시트
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-BS-01 | 집중 카테고리 | 시트 | [목표\|기록]·이름·반복·알림·메모 | A | app/shell › 타임라인 빈칸 탭 → 시트에서 목표 적기 |
| TC-BS-02 | 낭비 카테고리 | 시트 → 원인 칩 저장 | 목표/기록 선택 없음, 태그 저장 | A | app/shell › 시트로 낭비 기록 추가…; data/repos › 낭비 원인 태그 저장·후보 |
| TC-BS-03 | 일반 카테고리 | 시트 | 시간만 | E | – |
| TC-BS-04 | 기록 → 목표 / 목표 → 기록 | 종류 바꿔 저장 | pending / 반복 연결·상태 삭제 | A | data/repos › 기록을 목표로 바꾸면…; repos_extra › 목표를 기록으로 바꾸면… |
| TC-BS-05 | 마지막에 기록 선택 | 앱 재시작 후 시트 | 기본값 = 기록 | E | – |
| TC-BS-06 | 기록 가운데와 겹침 | 덮어쓰기 | 기존 기록이 둘로 | A | data/repos › 덮어쓰기: 가운데가 겹치면…; core/blocks › 덮어쓰기… |
| TC-BS-07 | 겹침 | 빈 시간만 채우기 | 여러 조각, 남는 시간 없으면 저장 안 함 | A | data/repos › 빈 시간만 채우기…; repos_extra › 빈 시간만 채우기: 여러 조각… |
| TC-BS-08 | 목표 위에 기록 | 저장 | 겹침 질문 없이 저장 | A | data/repos › 목표와 기록은 겹쳐도 된다 |
| TC-BS-09 | 블록 수정 | 자기 자신과 비교 / 목표끼리 | 겹침 아님 / 덮어쓰기 | A | repos_extra › 자기 자신과는…, 덮어쓰기: 다른 기록이…, 목표끼리 덮어쓰기 |
| TC-BS-10 | 시작 23:00 | 끝 04:00 | 다음 날 04:00까지 블록 | A | app/block_sheet_time › 23:00 – 04:00 |
| TC-BS-11 | 시작 03:00 | 끝 05:00 | 경계 넘는 블록 | A | app/block_sheet_time › 03:00 – 05:00 처럼… |
| TC-BS-12 | – | 시작 = 끝 / 끝 > 시작 | 거절 / 그대로 | A | app/block_sheet_time › 같은 시각은 거절, 끝이 시작보다 늦으면 그대로 |
| TC-BS-13 | 기록 | 분할 | 두 블록 | A | data/repos › 분할; repos_extra › 기록은 나눌 수 있다 |
| TC-BS-14 | 확정된 목표 | 분할 | 거부 | A | repos_extra › 확정된 목표는 나누지 않는다 |
| TC-BS-15 | 반복 목표 | 이후 모두 삭제 | 이후 회차 삭제, 이전 유지 | A | data/repos › 이후 반복 모두 삭제 |
| TC-BS-16 | 블록 | 삭제 [이 블록만] | 해당 블록만 삭제, 다시 생기지 않음 | A | data/repos › 매일 반복: … 지운 회차는 다시 안 생김 |
| TC-BS-17 | 시트 | [+ 새 카테고리] / 칩 길게 누르기 | 만들고 선택 / 편집 시트 | E | – |
| TC-BS-18 | 기록 단위 60 / 30 / 10분 | 직접 입력 08:40 / 08:44 / 08:44, 23:40(60분) | 09:00 / 08:30 / 08:40, 00:00(다음 시각으로 넘김) — 가장 가까운 단위 | A | app/block_sheet_time › 직접 입력 시각은 기록 단위에 맞춘다 |
| TC-BS-20 | 입력 시트가 열려 있음 | 시트 안에서 안내(예: 끝 = 시작) | 안내가 시트 위에 보이고 2초 뒤 사라짐 (SnackBar 아님) | A+E | app/block_sheet_time › 시트 위 안내는 오버레이에 |
| TC-BS-21 | 집중·낭비·일반 카테고리 | 입력 시트 "무엇을 할까요?" | "집중"·"낭비"·"일반" 머리 아래 그 종류 스티커만 묶여 보임(빈 종류는 머리도 없음) | A+E | app/fix_device › 종류별 묶음 |
| TC-BS-19 | 단위 1시간 | 시트 연필로 08:40–08:45 입력 | 09:00–09:00이 되어 "끝 시각은 시작과 달라야 해요", 맞춰졌으면 "기록 단위(1시간)에 맞췄어요" 안내 | E | – |

### PC 목표 확정
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-PC-01 | 목표(일부 기록 있음) | ✓ 했어요 | 빈 구간에 기록 + done | A | data/repos › 했어요: 빈 시간에 기록 생성 + done… |
| TC-PC-02 | done 목표 | 되돌리기 | 만든 기록 삭제 + pending | A | data/repos › 했어요…, 되돌리기… |
| TC-PC-03 | 목표 | ✕ 못 했어요 | skipped | A | data/repos › 못 했어요 |
| TC-PC-04 | skipped | 되돌리기 | pending | A | repos_extra › 못 했어요를 되돌리면 pending |
| TC-PC-05 | 어제 미확인 목표, 겹치는 기록 없음 | 하루 시작 경과 후 앱 실행 | 기록 생성 + auto | A | data/repos › 겹치는 기록이 없는 목표만 auto…; core/blocks › 조금도 겹치지 않는 목표만 |
| TC-PC-06 | 조금이라도 겹치는 기록 | 자동 확정 | pending 유지 | A | data/repos › …겹치면 pending 유지 |
| TC-PC-07 | 첫 실행 | 자동 확정 | 처리 없이 어제로 표시 | A | data/repos › 첫 실행(값 없음)은…; core/blocks › 처리할 날… |
| TC-PC-08 | 설정 OFF | 자동 확정 | 처리 안 함, 표시는 어제로 | A | data/repos › 설정 OFF면…; repos_extra › 설정 OFF여도… |
| TC-PC-09 | 며칠 안 열었음 | 앱 실행 | 여러 날 한꺼번에 | A | repos_extra › 여러 날을 한꺼번에 처리 |
| TC-PC-10 | 하루 시작을 걸친 목표 | 자동 확정 두 번 | 한 번만, 기록은 지금까지만 | A | repos_extra › 하루 시작을 걸친 목표는 한 번만… |

### RP 반복 목표
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-RP-01 | – | 매일·평일·요일 규칙 | 해당 날만 | A | core/blocks › 매일·평일·요일 |
| TC-RP-02 | 끝나는 날 | 생성 | 시작 전·끝난 뒤 제외 | A | core/blocks › 끝나는 날·시작 전은 제외 |
| TC-RP-03 | 매일 반복 | 생성 → 9주 뒤 주 열기 | 처음 8주, 이후 이어서 생성 | A | core/blocks › 처음 생성 범위…; data/repos › 매일 반복: 8주 생성… |
| TC-RP-04 | 회차 하나 삭제 | 주 다시 열기 | 다시 안 생김 | A | data/repos › 매일 반복… |
| TC-RP-05 | 일부 회차가 기존 목표와 겹침 | 생성 | 겹친 회차 건너뜀, 수 반환·안내 | A | repos_extra › 첫 회차 겹침 확인 + … |
| TC-RP-06 | 모든 회차 겹침 | 생성 | 0개, 규칙 남기지 않음 | A | repos_extra › 모두 겹치면 0개… |

### TM 타이머
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-TM-01 | – | 시작 → 정지 | 기록 생성 | A | data/repos › 시작 → 정지 = 기록…; app/shell › 빠른 시작 → 타이머 바 → 멈추기 = 기록 |
| TC-TM-02 | 1분 미만 | 정지 / 전환 | 저장 안 함 / tooShort | A | data/repos › …1분 미만은 저장 안 함; repos_extra › 전환 시 이전 타이머가 1분 미만이면… |
| TC-TM-03 | 실행 중 | 다른 카테고리 시작 | 이전 것 저장 후 새로 시작 | A | data/repos › 전환… |
| TC-TM-04 | 기존 기록과 겹침 | 정지 | 기존 기록 덮어쓰기 | A | repos_extra › 정지 시 겹친 기존 기록을 덮어쓴다 |
| TC-TM-05 | 진행 중 같은 카테고리 목표 | 시작 → 정지 | 목표 연결, done(1분 미만이면 pending, 시간 안 맞으면 연결 안 함) | A | data/repos › 진행 중인 같은 카테고리 목표와 연결…; repos_extra › 시간이 안 맞는…, 1분 미만 정지면… |
| TC-TM-06 | 실행 중 | 새 DB 연결(앱 재실행) | 시작 시각으로 복원 | A | repos_extra › 새 DB 연결에서도… |
| TC-TM-07 | 실행 중 | 시작 시각 고치기 | 지금보다 늦으면 거부 | A | data/repos › 취소·시작 시각 고치기; repos_extra › 시작 시각은 지금보다… |
| TC-TM-08 | 실행 중 | 취소 | 기록 없음 | A | data/repos › 취소·시작 시각 고치기 |
| TC-TM-09 | 실행 중 | 다른 페이지 이동 | 모든 화면 아래 타이머 바 | A | app/shell › 빠른 시작 → 타이머 바… |

### TO 할 일
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-TO-01 | – | 추가·체크·편집·삭제 | 반영, 개수 제한 없음 | E | – |
| TC-TO-02 | 미완료 할 일 | 넘기기 | 다음 날 새 항목 + 원래 "→ 넘김" | A | data/repos › 넘기기… |
| TC-TO-03 | 어제 미완료 | 오늘 첫 진입 두 번 | 한 번만 묻기 | A | data/repos › 어제 미완료 가져오기… |
| TC-TO-04 | 할 일 | ⏰ 시각 지정 | 알림 저장·예약 | A | data/m3 › 스냅샷…(할 일); core/notify_plan › 할 일·시간 계획 |

### DF ⑤ Daily feedback
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-DF-01 | – | 오늘 칸 입력 | 저장(두 번 써도 한 행) | A | app/shell › Daily · Tracker · Feedback 입력이 저장된다; data/repos › 회고·…일일 피드백 저장 |
| TC-DF-02 | – | 페이지 열기 | 오늘 칸 자동 펼침, 지난날 작성 여부 | E | – |
| TC-DF-03 | – | 미래 칸 | 비활성 | E | – |
| TC-DF-04 | – | 주간 메모 입력 | 저장 | E | – |
| TC-DF-05 | 12/1 "적용할 것" = "일찍 자기

물 2L" | [내일 할 일로] | 12/2 할 일 2개(빈 줄 제외), 안내 "내일 할 일에 2개 넣었어요" | A | data/m7 › 적용할 것 → 다음 날 할 일 |
| TC-DF-06 | 12/2에 "물 2L"이 이미 있음 | 다시 [내일 할 일로] | 같은 할 일은 건너뜀, 모두 있으면 "이미 내일 할 일에 있어요" | A+E | data/m7 › 같은 할 일은 건너뜀; app/m7 › Daily [내일 할 일로] |

### TT ⑥ Time tracker
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-TT-01 | 주 기록·목표 시간 | Focus hours | 사용 시간·목표·달성률 | A | app/autofill › Step 5 일주일 12시간 → … 달성률 |
| TC-TT-02 | – | 느낀 점 입력 | 저장 | A | app/shell › Daily · Tracker · Feedback… |
| TC-TT-03 | 허용 시간 초과 | Waste hours | 낭비율 > 100% ⚠ | A | app/shell › Waste hours: 허용 시간을 넘으면 낭비율 ⚠ |
| TC-TT-04 | 낭비 기록 | 추천 | 낭비 많은 2시간대(하루 끝·시작 잇지 않음) | A | core/blocks › 낭비가 가장 많은 2시간 구간, 낭비 시간대는… |
| TC-TT-05 | 낭비 기록 | 추천 | 많이 쓴 낭비 카테고리·원인 태그 | A | core/blocks › 가장 많이 쓴 낭비 카테고리… |
| TC-TT-06 | – | 원인 6칸·해결 5칸 입력 | 저장 | A | data/repos › 회고·주간 피드백… |
| TC-TT-07 | 다음 주에 적용할 것 | [다음 주 Memo로] | 다음 주 Memo에 추가 | A | data/repos › weeks 행 자동 생성 + 다음 주 Memo로 |

### WF ⑥ Weekly feedback
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-WF-01 | – | Q1~Q3·점검 입력 | 저장(한 행) | A | app/shell › Daily · Tracker · Feedback…; data/repos › 회고·주간 피드백… |
| TC-WF-02 | Weekly focus 수치 | 결과 입력 | 달성률, 달성/미달성 질문 분기 | E | – |
| TC-WF-03 | 지난주 답변 | 지난주 보기 | 표시 | E | – |
| TC-WF-04 | 월간 주간 계획 | 이번 주 목표 | 기본값 표시 | A | app/autofill › 월간 주간 계획 → … Weekly feedback 기본값 |

### FB ① Focus board
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-FB-01 | – | 연속 추가 | 미배치 트레이에 쌓임 | A | app/monthly › Focus board: 연속 추가 → … |
| TC-FB-02 | 항목 | 순서 변경·밀어서 삭제 → 되돌리기 | 반영, 목표 연결까지 복원 | A | data/month_repo › Focus board: 추가·순서…, Focus board 되돌리기는… |
| TC-FB-03 | 미배치 항목 | 사분면 고르기 창(P-08) | 사분면에 배치 | A | app/monthly › Focus board: … 사분면 고르기(P-08) |
| TC-FB-04 | 항목 | 사분면으로 끌어 놓기 | 배치 | E | – |

### MF ① Monthly focus
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-MF-01 | Focus board 항목 | 목표 고르기 | 월 목표 추가, 첫 목표 ★ | A | app/monthly › 목표 고르기 → 첫 목표 ★… |
| TC-MF-02 | 목표 5개 | 6번째 추가 | 거부 | A | data/month_repo › 목표 5개 제한… |
| TC-MF-03 | 목표 여러 개 | ★ 바꾸기·순위·삭제 | ★는 하나, 순위 당기기 | A | data/month_repo › 목표 5개 제한, 첫 목표 ★, ★는 하나… |
| TC-MF-04 | ★ 목표 | 수치·기한·결과 | 저장(수치 없이도) | A | data/month_repo › 집중 목표 수치·기한·결과… |
| TC-MF-05 | – | 시간 계획 저장, 시간대 토글 | 저장, 토글 반영 | A | data/month_repo › months 자동 생성 + 시간 계획 저장, 시간대 토글은… |
| TC-MF-06 | – | 실천 계획 + 방해요소 | 저장 | A | data/month_repo › 실천 계획 + 방해요소 목록 |
| TC-MF-07 | 시간 계획·목표 | SMART 근거 | M·A(⚠)·R·T 판단, 가용 시간 계산 | A | core/month › SMART 근거…, 일주일 N시간 × 주 수 우선… |
| TC-MF-09 | 11월 Monthly FB에 Q1 다음 달·액션 적음 | 12월 Monthly focus | 맨 위 "지난달 피드백 — 다음 달은?" 카드에 적힌 줄만 | A+E | app/m7 › Monthly focus 지난달 피드백 |
| TC-MF-10 | 지난달 답 없음 | Monthly focus | 카드 없음 | A | app/m7 › Monthly focus 지난달 피드백 |
| TC-MF-08 | 5주인 달 | 주간 계획 | 1~5주 입력, 빈 값은 삭제 | A | data/month_repo › 주간 계획: 저장·덮어쓰기… |

### CA ③ Calendar
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-CA-01 | 2026-12 일요일 시작 / 2026-05 | 격자 | 5줄(11/29~1/2) / 6줄 | A | core/month › 달력 격자 그룹 |
| TC-CA-02 | 집중 기록 | 색 단계 | 경계값대로 단계 | A | core/month › 단계 경계 |
| TC-CA-03 | – | 메모 추가 | 상세·칸 • 표시 | A | app/monthly › Calendar: 메모 추가…; data/month_repo › 캘린더 메모·일정… |
| TC-CA-04 | – | 01:00~02:00 일정 + 목표 블록 | 다음 달력 날짜에 표시, 블록 생성 | A | app/monthly › Calendar: 01:00~02:00 일정… |
| TC-CA-05 | – | 주 번호 길게 누르기 | 그 주 Weekly(목요일 규칙) | A | app/monthly › Calendar: 주 번호 길게 누르기… |

### CH ③ Challenges
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-CH-01 | – | 만들기 → 오늘 체크 | 연속일 1 | A | app/monthly › Challenges: 만들기 → 오늘 체크 → 연속일 |
| TC-CH-02 | 체크 이력 | 연속일 계산 | 오늘/어제부터, 달 넘어 이어짐, 기준 날 규칙 | A | core/month › 챌린지 연속일 그룹, 연속일 기준 날… |
| TC-CH-04 | 11월 챌린지 A·B·C, 12월에 B | 지난달 챌린지 가져오기 | A·C만 빈 2칸에(체크 없이), 반환 2 | A | data/m7 › 챌린지 이월 |
| TC-CH-05 | 12월 Challenges, 빈 칸 있음·지난달 챌린지 있음 | [지난달 챌린지 가져오기] | 가져오고 버튼은 빈 칸이 없거나 가져올 것이 없으면 숨김 | A+E | app/m7 › Challenges 지난달 챌린지 가져오기 |
| TC-CH-03 | 체크 | 토글·삭제 / 미래 날 | 반영 / 체크 불가 | A+E | data/month_repo › 챌린지: 체크 토글…; 미래 불가는 E |
| TC-CH-06 | 12월 챌린지 3개 | Challenges 화면 → [+ 챌린지 추가] → 제목 저장 | 4번째 카드(체크 가능), 5개가 되면 버튼 숨김, 0~2개일 땐 버튼 없음 | A+E | app/monthly › 챌린지 추가 |
| TC-CH-07 | 11월 A~E 5개, 12월 X·Y 2개 | 지난달 챌린지 가져오기 | A·B·C 3개만 가져와 12월 5개 | A | data/m7 › 챌린지 5개 제한·이월 |
| TC-CH-08 | 12월 5개 | addChallenge | null, 행 그대로 | A | data/m7 › 챌린지 5개 제한·이월 |

### MB ② Monthly feedback
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-MB-01 | – | Q1·자유 노트 | 저장(scope month) | A | app/monthly › Monthly FB…; data/month_repo › 월 피드백은 scope month로… |
| TC-MB-02 | 주별 목표·기록 | 월 통계 카드 | 값이 있는 주만 분자·분모 | A | core/month › 월 비율… |

### AF 자동 입력
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-AF-01 | 월간 주간 계획 | Weekly·오늘·Weekly feedback 열기 → 시트 저장 | 기본값 표시 → 저장 후 그 주 값 | A | app/autofill › 월간 주간 계획 → … |
| TC-AF-02 | 일주일 N시간 / 매일만 / 없음 | 목표 시간 | N / 매일 × 7 / 없음, 주 값이 우선 | A | app/autofill › 기본 목표 시간…, Step 5 일주일 12시간… |

### CT 카테고리
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-CT-01 | 이름 | 아이콘 추천 | 낱말 추천, 없으면 종류 기본 | A | core/blocks › 이름 낱말로 추천… |
| TC-CT-02 | – | 묶음판·팔레트 | 묶음 14개, 6색 | A | core/blocks › 모든 묶음은 14개… |
| TC-CT-03 | – | 즐겨찾기 5번째 / 순서 변경 | 거부 / 반영 | A | data/repos › 첫 실행 추천… 즐겨찾기 최대 4개, 순서 바꾸기 |
| TC-CT-04 | – | 보관·되살리기 | 목록에서 빠짐·즐겨찾기 꺼짐 | A | data/repos › 보관하면… |
| TC-CT-05 | pending 목표 | 집중 → 낭비 | 기록으로 / 삭제, 확정 목표는 기록만 남김 | A | data/repos › 집중 → 낭비…; repos_extra › 확정된 목표는 목표 표시만… |
| TC-CT-06 | 카테고리 기본 알림 | 목표 블록 | 기본 알림 예약 | A | data/m3 › 스냅샷: 블록 알림(직접·카테고리 기본)… |

### ST 설정
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-ST-01 | – | 하루 시작·단위·자동 확정 변경 | 저장, 화면 반영 | E | – |
| TC-ST-02 | – | 주 시작 변경 | 확인 창 → 주차 다시 계산 | E | – |
| TC-ST-04 | 설정 > 화면 | 어둡게 → 밝게 → 시스템 따라 | 바로 바뀌고 settings.theme_mode 저장, 재시작해도 유지, 시스템 따라는 기기 밝기를 따른다 | A+E | app/dark › 화면 모드 전환·저장 |
| TC-ST-03 | – | 카테고리·알림·데이터·라이선스 | 각 화면 열림 | E | – |
| TC-ST-05 | 인증 가능 기기, 잠금 꺼짐 | [앱 잠금] 켜기 → 인증 성공 / 취소 | 성공: settings.app_lock=1 / 취소: 꺼진 채 | A | app/app_lock › 켜기·끄기 |
| TC-ST-06 | 인증 불가 기기 | [앱 잠금] 켜기 | 안내 "기기에 화면 잠금…", 꺼진 채 | A | app/app_lock › 켜기·끄기 |
| TC-ST-07 | 잠금 켜짐 | 앱 시작 → [잠금 해제] 실패 → 성공 | 잠금 화면(다이어리 안 보임) → 그대로 → 다이어리 | A | app/app_lock › 시작 잠금·해제 |
| TC-ST-08 | 잠금 켜짐, 해제됨 | 30초 나갔다 복귀 / 60초 나갔다 복귀 | 그대로 / 잠금 | A | app/app_lock › 복귀 잠금 60초 |
| TC-ST-09 | 기기 PIN 설정한 에뮬레이터 | 잠금 켜기 → 앱 다시 열기 → PIN 입력 | 잠금 화면 → 다이어리 | E | – |
| TC-ST-10 | 설정 화면 | 앱 정보 > [개인정보처리방침] | 처리방침 화면, 제목·시행일·1~12절 제목, 문의처가 보임. 릴리스 병합 매니페스트 `allowBackup=false`·`dataExtractionRules` | A·S | `test/app/privacy_test.dart` |

### NT 알림
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-NT-01 | 일일 22:30 | 예약 | 오늘부터 7일, 지난 시각 제외 | A | core/notify_plan › 매일 22:30…, 지난 시각은 제외 |
| TC-NT-02 | 작성 완료 | 예약 | 그날·다시 알림 생략, 주간 FB 완료 주 생략 | A | core/notify_plan › 작성 완료한 날은 생략…, 주간 피드백 완료한 주는 생략 |
| TC-NT-03 | 주간·월간 | 예약 | 주 시작·마지막날, 1~3일(목표 있으면 생략)·말일 | A | core/notify_plan › 주 시작(일)·…, 월간 목표 1일~3일…, 주 시작 월요일이면… |
| TC-NT-04 | 사용자 정의 | 예약 | 요일·매월 N일, 잘못된 규칙 건너뜀 | A | core/notify_plan › 사용자 정의…, 시각이 잘못된 규칙… |
| TC-NT-05 | 꺼짐·전체 OFF | 예약 | 없음, 작성 알림엔 [쓰기] | A | core/notify_plan › 꺼진 알림…, 작성 알림에는 [쓰기] 버튼 |
| TC-NT-06 | 목표 블록 | 예약 | 10분 전·시작·종료, 버튼 | A | core/notify_plan › 블록: 10분 전·시작·종료, 버튼 |
| TC-NT-07 | 입력 시트 ⏰ | 시작 알림 저장 | 블록 알림 저장·예약 | A | app/notify › 입력 시트 ⏰… |
| TC-NT-08 | 알림 버튼 | ✓ 했음 / ✕ 안 했음 / 이미 확정 | done·기록 / skipped / 무시 | A | app/notify › ✓ 했음 → …, 이미 확정된 목표에… |
| TC-NT-09 | 알림 버튼 | ▶ 타이머 시작 / 15분 연장 | 목표와 연결 / 저장·재예약 후 남음 | A | app/notify › ▶ 타이머 시작…, 15분 연장…; core/notify_plan › 15분 연장… |
| TC-NT-10 | 일정 | 예약 | 30분 전 | A | core/notify_plan › 일정 30분 전 |
| TC-NT-11 | 챌린지 | 예약 / ✓ 버튼 | 그 달·체크 안 한 날만 / 오늘 체크 | A | core/notify_plan › 챌린지 2건; app/notify › ✓ 체크 → 오늘 칸 체크 |
| TC-NT-12 | 할 일·시간 계획 | 예약 | 해당 시각 | A | core/notify_plan › 할 일·시간 계획(Step 5) |
| TC-NT-13 | 페이지 🔔(P-05) | 시간 바꾸기·끄기 | 재예약 | A | app/notify › Daily 탭 🔔 → … |
| TC-NT-14 | 알림 모아보기 / 방해 금지 | 전체 끄기 / 23~07시 | 예약 0 / 미룸(일정 제외, 다시 알림 포함) | A | app/notify › 알림 모아보기: 전체 끄기…; core/notify_plan › 방해 금지 그룹, 방해 금지는 다시 알림에도… |
| TC-NT-15 | 타이머 | 시작 / 정지 | 상시 알림 / 취소 | A+D | app/notify › 타이머 시작 → 상시 알림…; 실제 표시는 D |
| TC-NT-16 | 타이머 3시간 | 예약 | 장시간 경고(분 단위 문구) | A | core/notify_plan › 장시간 타이머 경고…, 장시간 문구… |
| TC-NT-17 | 앱 종료·백그라운드·실행 중 | 알림 탭·버튼 | 해당 페이지·날짜, 백그라운드 처리 후 재예약(앞으로의 알림이 그대로 남음 — E: `dumpsys alarm`) | A+D | app/notify › 모르는 버튼은…, 백그라운드 재예약…; 실제 동작은 D(06-m3 7절) |
| TC-NT-18 | 예약 있음 | 재부팅 / 정확한 알람 | 예약 유지 / 정시 | D | 06-m3 7절 목록 |
| TC-NT-19 | 체크인 켬, 기본 규칙, 08:00, 기록 09:30–10:00 | 계획 | 오늘 13·15·17·19·21시 5개(11시는 09–11 기록 있음 → 생략), 내일 6개, 본문 "11:00–13:00 기록이 비어 있어요" | A | core/notify_plan › 기록 체크인 |
| TC-NT-20 | 실행 중 타이머 12:30~, 13:10 / 꺼짐 / 간격 3h·10~16시 / 방해 금지 | 계획 | 13시 지남·15시는 타이머로 생략 / 없음 / 13·16시 / 미룸 | A | core/notify_plan › 기록 체크인 |
| TC-NT-21 | 이미 기본 알림을 심은 설치 / Weekly 🔔 | seedDefaults / 누르기 | checkin 행 1개만 추가(꺼짐) / 고르기 → 기록 체크인 P-05(시작·끝·간격) | A+E | data/m3 › 기본 알림…; app/notify › Weekly 🔔 기록 체크인 |

### BK 백업·복원·CSV
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-BK-01 | 데이터 | 백업 만들기 | 파일 생성·검증 ok, 파일 저장 창 → 저장하면 "내 파일에 저장했어요", 그 파일을 [백업에서 복원]에서 고를 수 있음 | A+E | data/m3 › 백업 파일 생성 → 검증 ok…; 공유 시트는 E |
| TC-BK-02 | 손상·버전 초과·다른 파일 | 복원 | 거부 | A | data/m3 › 백업 파일 생성 → … 손상·버전 초과·다른 파일 |
| TC-BK-03 | 정상 백업 | 복원 | 안전 사본, 교체, 다시 열면 백업 내용 | A | data/m3 › 복원: 현재 DB를 안전 사본으로… |
| TC-BK-04 | 기록 | CSV | BOM·머리줄·논리적 날짜·태그 | A | data/m3 › CSV: BOM… |
| TC-BK-05 | 동기화 연결된 DB의 백업 | 복원 | 복원된 DB의 `device_id`가 백업과 다르고 `seen:*`·`last_sync_at` 없음, `account`·기록 유지 (설계 21 4-1절, 다른 폰에서 복원해도 동기화 파일이 겹치지 않음) | A | data/m3 › 복원: 동기화 기기 ID 새로… |

### SY 기기 간 동기화
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-SY-01 | v6 DB | 블록 추가·수정·삭제 | sync_rows에 uid·수정 시각, 삭제 표시 | A | data/sync › 추적 트리거 |
| TC-SY-02 | 챌린지+체크, insertOrReplace, settings 화면 모드만 변경 | 챌린지 삭제(CASCADE) / 같은 id로 replace / theme 변경 | 체크도 삭제 표시 / uid 유지 / settings 수정 시각 그대로 | A | data/sync › 추적 트리거 |
| TC-SY-03 | v5 DB에 데이터 | v6로 열기 | 모든 행이 sync_rows에(자연 키 uid) | A | data/migration › v5 → v6 |
| TC-SY-04 | 기기 A에서 기록·피드백 작성 | B가 A 스냅샷 합치기 | B에 같은 내용, 카테고리 참조 유지 | A | data/sync › 두 기기 합치기 |
| TC-SY-05 | 같은 블록을 A(10:00)·B(10:05)가 수정 | 서로 합치기 | 둘 다 B 내용 | A | data/sync › 두 기기 합치기 |
| TC-SY-06 | A가 블록 삭제 | B 합치기 | B에서도 삭제, B가 그 뒤 수정했으면 B 유지 | A | data/sync › 두 기기 합치기 |
| TC-SY-07 | 목표→기록 연결(plan_block_id)·할 일 이월(carried_from_id) | 합치기 | 자기 참조가 새 기기 id로 이어짐 | A | data/sync › 두 기기 합치기 |
| TC-SY-08 | 두 기기 모두 기본 카테고리로 시작, 같은 날 피드백 각자 작성 | 합치기 | 카테고리 중복 없음, 피드백 한 행(나중 것) | A | data/sync › 중복 없이 합쳐짐 |
| TC-SY-09 | A 다크·잠금 켬, 타이머 실행, 주 시작 월요일 | B 합치기 | B 화면 모드·잠금·타이머 그대로, 주 시작은 월요일 | A | data/sync › 중복 없이 합쳐짐 |
| TC-SY-10 | MemoryRemote, 기기 A·B | A 동기화 → B 동기화 → A 동기화 | 파일 2개, 두 DB 같은 내용, 바뀐 파일만 받음 | A | data/sync › 원격 왕복 |
| TC-SY-11 | 원격 오류 | 동기화 | 실패 결과, DB 그대로 | A | data/sync › 원격 왕복 |
| TC-SY-12 | 설정 > 데이터 | 연결 전/후 | 연결 버튼 / 이메일·마지막 시각·지금 동기화 | A+E(+D) | app/sync › 설정 화면 |
| TC-SY-13 | 다른 기기 스냅샷이 원격에 있음(카테고리·주 시작 월요일·기록) | 첫 실행 → [구글 계정으로 불러오기] | 첫 설정 없이 오늘 보기, 카테고리·주 시작·기록이 원격과 같음, 기본 알림 두 벌 없음 | A+D | app/sync › 첫 실행 불러오기 |
| TC-SY-14 | 원격 비어 있음 / [처음 시작하기] | 첫 실행 | "불러올 기록이 없어요" 후 1단계 / 바로 1단계 | A | app/sync › 첫 실행 불러오기 |
| TC-SY-15 | 구글 로그인이 예외로 실패 | 설정 [구글 계정 연결] / 첫 실행 [구글 계정으로 불러오기] | 창 `sync-error`에 원인 안내와 오류 코드(예: `clientConfigurationError`)가 보이고 [확인]으로 닫힘, 연결 안 된 상태 유지 | A | app/sync › 연결 실패: 오류 코드 창… |
| TC-SY-16 | 연결됨, 마지막 동기화 1분 전 / 10초 전 / 첫 인증 실패 | 앱 시작·복귀 자동 동기화 | 받아옴 / 건너뜀 / 3초 뒤 한 번 더 시도해 받아옴 (설계 22 2절) | A | app/sync › 자동 동기화… |
| TC-SY-17 | 체크인 15:00·17:00 예약, 지금 14:00 / 14:59 / 체크인 없음 | 직전 알람 시각 계산 | 14:58 / 16:58(2분 안은 건너뜀) / 없음, 체크인 아닌 알림은 무시 (설계 23 4절) | A | core/notify_plan › 체크인 직전 동기화 시각 |
| TC-SY-18 | 체크인 켬, 동기화 연결됨 / 안 됨 | 재예약 | 첫 체크인 2분 전 알람 / 알람 취소 | A | data/background_sync › 재예약: 직전 알람 |
| TC-SY-19 | A 연결됨, 원격에 B의 13–14 기록, A에 15:00 체크인 예약 | 백그라운드 동기화 / 미연결 / 인증 실패 / 30초 안 | 기록 받고 15:00 체크인 빠짐 / 원격 안 건드림 / 체크인 그대로 / 받지 않음 (설계 23 3절) | A+D | data/background_sync › 백그라운드 동기화… |
| TC-SY-20 | 설정 > 데이터 | 연결 / 연결 끊기 / 연결된 채 시작 | 주기 작업 켜짐 / 꺼짐·직전 알람 취소 / 켜짐 | A | data/background_sync › 주기 작업… |

### SS 통계
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-SS-01 | – | 일·주·월·직접 기간 | 범위·이전 기간, 04시 기준 | A | core/stats › 일·주·월·직접과 이전 기간, 범위 = 하루 시작… |
| TC-SS-02 | 기록·목표 | 요약 | 합계·목표 집중·수행률·자동 비중·증감·미기록 | A | core/stats › 합계·목표 집중… |
| TC-SS-03 | 목표 지정·허용·수치 | 요약 | 달성률·낭비율·목표 달성률 | A | core/stats › 목표 지정·허용 낭비·수치 목표 |
| TC-SS-04 | 주 데이터 | 통계 화면 | 집중·낭비·증감·달성률 카드 | A | app/stats › 주 요약… |
| TC-SS-05 | – | 기간 전환·이동 | 값 갱신, 깜빡임 없음 | A | app/stats › 기간 전환(월·일)·이동… |
| TC-SS-06 | 기록 | 카테고리 분포 | 비율 | A | core/stats › 카테고리 분포…; app/stats › 주 요약…, 분포 |
| TC-SS-07 | 경계 넘는 블록 | 히트맵 집중/낭비 | 시간대별 값, 전환 | A | core/stats › …히트맵(하루 경계…); app/stats › …히트맵 전환 |
| TC-SS-08 | 목표 | 목표 vs 기록 | 끝난 목표만 | A | core/stats › 목표 vs 기록: 끝난 목표만 |
| TC-SS-09 | 챌린지 | 습관 | 최장 연속, 월 기간은 그 달만 | A | core/stats › …최장 연속; app/stats › 미래 기간에서… |
| TC-SS-10 | 추세 막대 | 탭 | 그 주 Weekly | A | app/stats › 추세 막대 탭… |
| TC-SS-11 | 낭비 기록 3개(환경:집 2·감정:피곤 1, 하나는 기간 밖으로 걸침)·집중 기록에 태그 | causeFrequency | 환경·집 2회(겹친 분만), 감정·피곤 1회, 집중 태그 제외, 횟수→시간 순 | A | core/stats › 낭비 원인 빈도 |
| TC-SS-12 | 원인 태그 없음 | 통계 주 화면 | "원인을 고른 낭비 기록이 없어요" | A | app/stats › 낭비 원인·회고 추세 |
| TC-SS-13 | 이번 주 피드백 Q1=O·Q3=X | 통계 주 화면 | 회고 추세 마지막 열에 Q1 O·Q2 없음·Q3 X 점 | A | app/stats › 낭비 원인·회고 추세 |
| TC-SS-14 | 회고 추세 | 열 탭 | 그 주 ⑥ Feedback(월 기간이면 Monthly FB) | A+E | app/stats › 낭비 원인·회고 추세 |

### HW 홈 화면 위젯
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-HW-01 | 12월 1주차 데이터 | 주간 데이터·그림 | 제목·focus·달성률 30%·요일 합계·오늘 열·지금 위치 | A | app/home_widgets › 위젯 데이터…, 위젯 그림… |
| TC-HW-02 | 12월 데이터 | 월간 데이터·그림 | ★ 목표 4/10·달성률 6%·칸 42개·메모·일정 | A | app/home_widgets › 위젯 데이터…, 위젯 그림… |
| TC-HW-03 | 기기 | 위젯 목록에서 4×4 추가(여러 개) | 그림 표시, 앱 열기 전 안내 문구 | D/E | 09-m6 5절 1·2 |
| TC-HW-04 | – | 위젯 주소 | today/weekly/calendar → payload, 다른 주소 거부 | A | app/home_widgets › 위젯 주소 → 앱 이동 |
| TC-HW-05 | 위젯 | 요일 열·날짜 칸·머리 탭(앱 종료/백그라운드) | 그날 오늘 보기 / Weekly / Calendar | D/E | 09-m6 5절 3 |
| TC-HW-06 | 앱 실행 중 | DB 변경 | 2초 모아 다시 그림 | A+E | app/home_widgets › 갱신기…; 실제 위젯 반영은 E |
| TC-HW-07 | 4×4 칸이 세로로 긴 기기 | 위젯 추가 후 앱 열기 | 그림이 칸 비율로 그려져 글자가 늘어나지 않고, 투명 칸과 그림 칸이 맞음 | A+E | app/home_widgets › 위젯 칸 비율 → 그림 크기, 세로로 긴 위젯… |
| TC-HW-08 | 13:30, 13–15시 pending 목표·16시 목표, 기록 집중 2h·낭비 30m | 오늘 위젯 데이터 | "지금 13:00–15:00 …"·id = 13시 목표, 합계 문구 / 13시 목표 확정 후엔 "다음 16:00–…", 목표 없으면 빈 줄 | A | app/m7e › 오늘 위젯 데이터 |
| TC-HW-09 | 즐겨찾기 2개, 타이머 없음 / 실행 중 | 타이머 위젯 데이터 | 버튼 2개(이모지·이름·id) / running=1, 라벨, 시작 ms | A | app/m7e › 타이머 위젯 데이터 |
| TC-HW-10 | 12월 챌린지 4개, 하나는 오늘 체크·연속 2일 | 챌린지 위젯 데이터 | 앞 3개, 체크 1, 연속 2 | A | app/m7e › 챌린지 위젯 데이터 |
| TC-HW-11 | pending 목표 | `timetracker://widget/done?id=` | 기록 생성 + done, 이미 확정·없는 id는 무시 | A | app/m7e › 버튼 처리 |
| TC-HW-12 | – | `start?cat=` → 다른 `start?cat=` → `stop` | 시작 → 전환(이전 저장) → 기록, 보관·없는 카테고리 무시 | A | app/m7e › 버튼 처리 |
| TC-HW-13 | 챌린지 | `check?ch=&date=오늘` 두 번 / 어제 날짜 | 체크 → 해제 / 무시 | A | app/m7e › 버튼 처리 |
| TC-HW-14 | 세 위젯 추가, 앱 종료 | 버튼(했어요·시작·멈추기·체크) | 위젯이 바뀌고 경과 시간이 흐르며, 앱을 열면 같은 데이터 | E | 설계 14 C3 |
| TC-HW-15 | 12월 1주차, 화 집중 3h·낭비 1h | 주간 요약 그림 | "12월 1주차"·"시간 달성률 30%"·요일 7개·"집중 3h · 낭비 1h", 화 집중 막대 = 최대 높이, 0분 요일은 막대 없음 / 크기 320×(320×비율, 0.35~1.0) | A | app/home_widgets › 주간 요약 그림 |
| TC-HW-16 | 위젯 추가 | 표시·누르기 | 그림 표시, 누르면 그 주 ④ Weekly | E | 설계 17 C3 |
| TC-HW-17 | 12월 챌린지 5개 | 위젯 데이터 / 위젯 | 3개 + `ch_more`=2 → "외 2개" | A+E | app/m7e › 챌린지 위젯 데이터 (TC-HW-10) |
| TC-HW-18 | ① 12/1(화) 13:30, 기록 09–12 공부·21–22 유튜브, 수요일 목표 ② 오늘 기록 15–17 "회의"(줄 경계 16시)·09–10 "보고서", 겹친 목표 "계획", 안 겹친 목표 "운동", 30분 일반 "산책" | 오늘 타임라인 데이터·그림 | ① "12월 1일 (화)", 집중 3h·낭비 1h, 오늘 블록만, 이름 "공부"·"유튜브", 눈금 04·14·16·02, 지금 선 ② "회의" 두 줄에 나뉨, "계획" 이름 없음, "운동"·"산책"(30분 = 1줄) 보임, 지금 선 48+9.5h×22, 비율 1.5면 320×480·위치 비례 | A | app/home_widgets › 오늘 타임라인… |
| TC-HW-19 | 위젯 추가 | 표시·누르기 | 그림 표시, 누르면 오늘 보기 / 주간 위젯 블록에 이름 | E | 설계 22 C5 |
| TC-HW-20 | 이번 주 기록 2시간 "보고서", 30분 식사, 기록과 겹친 목표 | 주간 위젯 그림 | "보고서" 보임, 30분 블록·겹친 목표 이름 없음 | A | app/home_widgets › 주간 위젯 이름… |

### SC 보안 (설계 24)
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-SC-01 | 원격 스냅샷에 `x = 1; DROP …` 같은 열 이름, settings `app_lock=1`·`theme_mode`, 블록 `id` | 합치기 | 허용 밖 열은 버림, 블록 반영됨, 로컬 앱 잠금·화면 모드 그대로, 로컬 id 유지 | A | data/security › 열 허용 목록 |
| TC-SC-02 | 원격에 정상 행 + 잘못된 행(필수값 null), settings 삭제 표시, `at`=먼 미래 | 합치기 | 정상 행만 반영(skipped 1), 설정 행 남음, 수정 시각은 now+1일로 잘림 | A | data/security › 잘못된 행… |
| TC-SC-03 | 원격에 손상 파일 + 정상 다른 기기 파일 / 첫 연결 0 처리 뒤 실패 | 동기화 / 다시 동기화 | 정상 파일은 받고 내 파일도 올림, 손상 파일은 다음에 다시 시도 / 그 사이 쓴 행은 0으로 안 바뀜 | A | data/security › 손상 파일… |
| TC-SC-04 | 기록 제목이 든 예외 | 로그 요약 | 예외 종류만(제목 없음) | A | data/security › 로그 요약 |
| TC-SC-05 | 앱 실행 중 | 앱 isolate에 `stopTimer`·`confirm`·`check` 응답 / 탭·`write` | 상태 그대로 / 해당 화면으로 이동 | A+E | data/security › 알림 응답 |
| TC-SC-06 | payload `x:99999999:1`, `x:20261332:1`, `x:2026120:1`, 위젯 uri `date=abc` | 이동 경로 계산 | 날짜 없음(오늘) | A | data/security › 날짜 검증 |
| TC-SC-07 | 앱 잠금 켬, 인증 확인이 예외 | 잠금 해제 시도 | 잠금 유지(앱 잠금 안 꺼짐) | A | app/app_lock › 인증 확인 예외… |
| TC-SC-08 | 백업 파일에 악성 트리거(블록 추가 시 카테고리 삭제)·뷰, 현재 앱 잠금 켬 | 복원 | 트리거·뷰 없음, 동기화 트리거 있음, applying '0', 앱 잠금 켜짐, 카테고리 그대로 | A | data/security › 복원: 트리거… |
| TC-SC-09 | user_version 0 파일 / 복원 3번 | 검증 / 복원 | 거부 / before_restore 사본 최신 2개 | A | data/security › 복원 검증·사본 |
| TC-SC-10 | 제목 `=HYPERLINK(…)`, 메모 `+1`, `-3`, `@a` | CSV | 각 글 칸 앞에 `'`, 숫자 칸은 그대로 | A | data/security › CSV 수식 |
| TC-SC-11 | 백업 바이트 + 비밀번호 | 암호화 → 복호화 / 틀린 비밀번호 / 머리 1바이트 조작 / 반복 수 0·1억 / 표지 없는 평문 SQLite | 원본과 같음 / 거부 / 거부 / 거부 / 평문으로 인식 | A | data/backup_crypto |
| TC-SC-12 | 비밀번호 창(확인 칸 있음) | 3자 / 두 칸 다름 / 4자 이상 같음 | 저장 버튼 꺼짐 / 꺼짐 / 켜지고 값 반환 | A+E | app/backup_password |
| TC-SC-13 | 연결됨 | [연결 끊기] / 철회 실패 | 권한 철회 호출, 계정 지움 / 그래도 끊김 | A | data/sync_account |
| TC-SC-14 | A 계정으로 동기화한 기록(seen·last_sync_at·first_zeroed) | 끊고 B 계정 연결 / 끊고 A 다시 연결 | 상태 지워짐 / 그대로 | A | data/sync_account |
| TC-SC-15 | 받은 설정 행 day_start_hour 24·week_start 0·grid 45·background "x"·long_timer 0·문자열 값 / 범위 안 | 합치기 | 행 건너뜀(skipped), 로컬 그대로 / 반영 | A | data/security › 설정 값 범위 |
| TC-SC-16 | `android/key.properties` 없음 | `flutter build apk --release` / `--debug` | 실패(안내 문구) / 성공 | S | – |

### RL 배포 도구 (설계 26)
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-RL-01 | 스크립트 인자 | `--track production` / 트랙 값 확인 | 인자 오류 / 요청 경로의 트랙은 항상 internal | A | test_play_upload(스킬) › 트랙 고정 |
| TC-RL-02 | pubspec `1.0.0+4` | 이름이 `harukan-1.0.0+3.aab`인 파일 | 버전 불일치로 멈춤(종료 코드 2) | A | test_play_upload(스킬) › 버전 |
| TC-RL-03 | `META-INF/UPLOAD.RSA`가 없는 AAB(디버그 서명) / 파일 없음 | 점검 | 멈춤 | A | test_play_upload(스킬) › 서명 |
| TC-RL-04 | listing 7절에 그 버전 항목 없음 / 노트 501자 / 노트 비어 있음 / 출시명 51자 | 점검 | 멈춤 | A | test_play_upload(스킬) › 출시 노트 |
| TC-RL-05 | 하루칸 저장소의 `play-upload.json`·`listing.md`·pubspec·`dist` AAB | 미리 보기 실행 | 종료 코드 0, 현재 버전 출시명과 `<ko-KR>` 본문 | S | – |
| TC-RL-06 | 키 파일 없음 | 인자 없이 실행 / `--upload` | 미리 보기 출력, 네트워크 호출 0 / 키 없음으로 멈춤 | A | test_play_upload(스킬) › 미리 보기 |
| TC-RL-07 | 가짜 세션 | 정상 / 트랙에 같은 코드 있음 / 업로드 500 / commit 실패 | insert→tracks.get→upload→update(draft, ko-KR)→commit / upload 전 멈춤+편집 삭제 / 편집 삭제 / 편집 삭제, 출력에 토큰·키 경로 내용 없음 | A | test_play_upload(스킬) › 업로드 흐름 |
| TC-RL-09 | `play-upload.json` 없음·JSON 오류·`track` 키·필수 키 없음·저장소 밖 경로(`../`, 절대 경로)·패키지 형식 오류·키가 저장소 안 | 실행 | 점검 실패(종료 코드 2), 네트워크 없음 | A | test_play_upload › 설정 오류 |
| TC-RL-10 | AAB 매니페스트 패키지가 설정과 다름 / 설정 이름이 실제 이름의 앞부분 | 실행 | 점검 실패 | A | test_play_upload › 패키지 대조 |
| TC-RL-08 | 사용자 서비스 계정 설정 완료 | 다음 버전 `--upload` | Play Console 내부 테스트에 draft 출시, 출시명·ko-KR 노트 일치 | D | – |

### NF 비기능
| TC | Given | When | Then | 방식 | 테스트 |
|---|---|---|---|---|---|
| TC-NF-01 | 비행기 모드 | 모든 화면 사용 | 오류 없음 | E | – |
| TC-NF-02 | – | 글꼴 로드·라이선스 | Pretendard 4굵기, OFL 등록 | A | app/font › 2건 |
| TC-NF-03 | 바뀐 UI 코드 | 리뷰 | 디자인 토큰(AppColors 등)만, 목표 점선/기록 실선 | R | – |
| TC-NF-09 | 빈 입력칸(예: Weekly focus 목표값 "2"·단위 "건") | 시트 열기 | 예시 글자는 `soft`로 흐리게 보여 입력값과 구분된다 | A+E | app/font › 입력칸 예시 글자는 soft |
| TC-NF-04 | 모든 위젯 테스트 | 실행 | overflow·예외 없음 | A | test/app 전체 |
| TC-NF-05 | 한국어 기기 | 시각 선택 | 24시간제 | E | – |
| TC-NF-06 | – | `flutter analyze` | No issues | S | – |
| TC-NF-07 | – | `flutter build apk --debug` | 성공 | S | – |
| TC-NF-08 | 기록 많은 주 | 타임라인 스크롤 | 끊김 없음 | E | – |
| TC-NF-10 | 모드 = 어둡게 | 팔레트 | AppColors.paper = #1C1D1B, pen = #8FB3E0, onInk = paper, ThemeData.brightness = dark | A | app/dark › 어두운 팔레트 |
| TC-NF-11 | v3 DB | v4로 열기 | theme_mode 컬럼 추가(기본 system), 데이터 유지 | A | data/migration › v3 → v4 |
| TC-NF-12 | 모드 = 어둡게 | 위젯 그림 | 위젯 그림 바탕은 밝은 card(#FFFFFF) | A | app/dark › 위젯은 밝게 |
| TC-NF-13 | 모드 = 어둡게 | 오늘·Weekly·입력 시트·월간 5탭·통계·설정·알림 화면 | 안 보이는 글자·흰 칸 없음, overflow 없음 | A+E | app/dark › 어둡게 주요 화면 렌더 |
| TC-NF-14 | 글 입력칸 | 빈 칸 / 글 입력 / 커서 | 질문 글자는 칸 위, 밑줄 rule → pen, 쓰는 중 tint-blue 바탕, 저장은 기존대로(0.6초) | A+E | app/m7d › 줄 노트 입력칸 |
| TC-NF-15 | Weekly feedback, 수치 목표 1/2 | 화면 | 요약 색 칸 4개, 목표 카드(진행 막대 50%·미달성 자동 선택), Q1 도장 누르면 O 채움(저장 q1Mark='O') | A+E | app/m7d › 피드백 카드·도장 |
| TC-NF-16 | Daily, 오늘 칸 1개 작성 | 화면 | 날 카드 작성 점 ●○○, 오늘 꼬리표, 질문 아이콘 | A+E | app/m7d › Daily 작성 점 |
| TC-NF-17 | 3버튼 내비게이션 바가 있는 기기 | 입력 시트 열기 | [닫기]·[기록하기]가 바 위에 다 보인다(바 높이만큼 아래 여백) | A+E+D | app/fix_device › 시트 아래 여백 |

## 3. 자동화 현황
- 자동(A) TC가 없는 E 항목은 보강 후보다. 해당 카테고리를 바꿀 때 위젯 테스트로 옮기는 것을 우선 검토한다.
- 미구현 요구사항(REQ-NT-07)은 개발 시 설계 단계에서 TC를 추가한다.

## 4. 에뮬레이터 확인 기록
### 2026-12-01 — `time_tracker_api36` (API 36, 1080×2400), 디버그 APK
| TC | 결과 | 메모 |
|---|---|---|
| TC-ON-02 | 통과(일부) | 아무것도 안 고르면 [다음] 비활성. 직접 추가는 미확인 |
| TC-ON-03·04 | 통과 | 기본값 04:00·일요일·1시간·자동 확정 ON, 알림 4종 기본 체크 |
| TC-ON-05 | 통과 | 권한 [허용 안 함]이어도 시작 완료 → 오늘 보기, 🔔에 빨간 점 |
| TC-TD-01·03·10 | 통과 | 날짜·주차, 집중/낭비 0분, "이번 달 목표 세우기", 할 일·빠른 시작·피드백 바로가기 |
| TC-TD-04·07 | 통과 | 10시 빈칸 탭 → 시트(10:00–11:00) → 목표 점선+빈 화살표, 지금 빨간 선 |
| TC-BS-01 | 통과 | 집중 카테고리: 목표/기록 선택·이름·반복·알림·메모 칩 |
| TC-TM-02·09 | 통과 | 빠른 시작 → 모든 탭 아래 타이머 바, 1분 안에 멈추면 "1분이 안 돼서 기록하지 않았어요" |
| TC-WK-04 | 통과 | 오늘 열 강조, 목표 = 테두리 |
| TC-NV-02 | 통과 | 월간 5탭·Focus board 안내 |
| 발견(경미) | 기록 | Weekly 그리드 시간 눈금 "04"가 첫 줄 아래로 밀려 04–06 간격이 좁아 보임(디자인 보정 후보, 동작 영향 없음) |

### 2026-12-01 (2차) — 알림·위젯 (같은 에뮬레이터, 앱 시간대 GMT)
| TC | 결과 | 메모 |
|---|---|---|
| TC-NT-06·07 | 통과 | 시트 ⏰ 시작·종료 알림 → 08:40·08:45 예약(`dumpsys alarm`), 08:40 시작 알림 + [▶ 타이머 시작][건너뛰기] |
| TC-NT-09·15 | 통과 | 앱을 열지 않고 [▶ 타이머 시작] → 상시 알림(경과 시간·[정지][전환]), [정지] → 상시 알림 사라짐 |
| TC-NT-17 | **실패 → 수정 → 통과** | 백그라운드 버튼 뒤 재예약에서 `tz.local` 미초기화(LateInitializationError)로 앞으로의 알림이 모두 사라짐. `LocalNotifier.ensureTimeZone()` 추가(06-m3 4.4절) 후 재검증: [정지] 전 13개 → 후 12개(장시간 경고만 빠짐), 오류 없음 |
| TC-NT-18 | 일부 | 정확한 알람 권한 없음(API 36 기본) → 대략 시각 예약(창 ±수 분). 이번엔 08:40:40 도착. 재부팅은 미확인 |
| TC-NF-05 | 통과 | 시각 선택기 24시간제(다이얼·키보드 입력) |
| TC-HW-03 | 통과 | 위젯 목록에 "월간 캘린더"·"주간 타임테이블" 4×4, 미리보기 "앱을 한 번 열면 표시돼요", 추가 시 그림 표시 |
| TC-HW-05 | 통과 | 앱 닫힌 상태: 월간 날짜(15일) → 12/15 오늘 보기, 월간 머리 → Calendar, 주간 요일 열(수 2) → 12/2 오늘 보기, 주간 머리 → Weekly |
| TC-HW-06 | 통과 | 앱을 연 뒤 위젯에 최신 기록(집중 1m·낭비 1m, 오늘 열, 지금 선, 10시 목표 테두리) |
| 참고 | 기록 | `adb shell am force-stop`은 Android 규칙상 예약 알림·위젯 탭 인텐트를 모두 지운다(사용자가 앱을 닫는 것과 다름) — 시험 때 쓰지 말 것 |
| 발견(경미) | 기록 | 위젯 그림이 칸 비율에 맞춰 세로로 늘어남(09-m6 5절 4), 위젯 합계 단위가 "1m"(앱은 "1분") — 디자인 보정 후보 |

### 2026-12-01 (3차) — 기록 단위 맞춤·디자인 보정 (변경 카테고리 BS·TD·WK·HW)
| TC | 결과 | 메모 |
|---|---|---|
| TC-BS-18 | 통과 | 자동: `snapTimeOfDay` 60/30/10분·자정 넘김 |
| TC-BS-19 | 통과(일부) | 연필로 12:20–13:40 입력 → 12:00–14:00(2시간). "기록 단위에 맞췄어요" 안내는 시트 뒤 화면에 떠서 보이지 않음 — 시트 안 안내 문구 전체의 기존 문제(아래) |
| TC-HW-07 | 통과 | 비율 1.289 저장, 주간·월간 그림 글자가 늘어나지 않음, 월간 25일 칸 탭 → 12/25 오늘 보기(투명 칸 일치) |
| TC-TD-04·TC-WK-04 | 통과 | 시각 숫자가 모두 시간 칸 위쪽 안에 고르게(04 포함) |
| 발견(기존) | 기록 | 입력 시트(바텀시트)에서 띄우는 토스트는 시트 아래 화면에 떠 가려진다("끝 시각은 시작과 달라야 해요" 등) |
| 정정 | 기록 | 위젯 합계 "1m"은 설계(04-m1: "3h", "3h10", "30m")와 앱 Weekly 합계와 같은 표기 — 결함 아님 |

### 2026-12-01 (4차) — 시트 위 안내 (변경 카테고리 BS + 공통 위젯 `showToast` 사용 화면: TD·FB)
| TC | 결과 | 메모 |
|---|---|---|
| TC-BS-20 | 통과 | 자동(오버레이·2초 뒤 사라짐·페이지는 SnackBar) + 에뮬레이터: 끝 = 시작으로 고르면 "끝 시각은 시작과 달라야 해요"가 시트 위(화면 위쪽)에 보임 |

### 2026-12-01 (5차) — 남은 확인 목록 (Q-16 결정: 확인 먼저)
| TC | 결과 | 메모 |
|---|---|---|
| TC-NT-18 | 통과 | 앱을 열지 않고 콜드 부팅 → 예약 11개 그대로 복원(`adb reboot`는 에뮬레이터가 멈춰 콜드 부팅으로 대체) |
| (정확한 알림) | 통과 | S-12 "정확한 시각 알림 꺼짐" + [허용하러 가기] → 시스템 'Alarms & reminders' → 허용 후 돌아오면 "허용됨", 예약 창 0(정시) |
| TC-BK-01 | 통과 | 백업 파일 `time_tracker_YYYYMMDD_HHMM.ttbak` 공유 시트(외부 전송은 안 함) |
| TC-BK-02·03 | 통과 | 파일 선택기 → 확인 창 → `before_restore.sqlite` 안전 사본 → [앱 닫기] → 다시 열면 백업 시점 데이터(백업 뒤 추가한 할 일 사라짐), 재예약 11개 |
| TC-BK-04 | 통과 | 기간 선택(지난달 가능) → 공유 시트, CSV = BOM + 머리줄 + 논리적 날짜·종류·카테고리·분·목표 상태 |
| TC-NV-06·07·08 | 통과 | 스와이프로 탭 이동, 헤더 → P-01(주차·목요일 안내·[오늘로]), 12/17 이동 후 [오늘로] 복귀 |
| TC-WK-01·02 | 통과 | Weekly focus "1 / 2ea · 50%", Memo 탭 이동 후에도 유지 |
| TC-TO-01 | 통과(추가) | 할 일 추가 → "할 일 0/1" |
| TC-DF-02·03·04 | 통과 | 오늘 칸 자동 펼침, 지난날 "미작성", 미래 날 흐림·안 열림, 주간 자유 메모 |
| TC-ST-02·03 | 통과 | 주 시작 변경 시 "기존 기록의 날짜 묶음이 바뀌어요" 확인 창, 설정 각 항목 |
| TC-NF-01 | 통과 | 비행기 모드에서 월간·통계 등 오류 없음 |
| TC-PC-05·TC-HW(날짜 변경) | 통과 | 시계를 12/2 10:00으로 → 앱이 떠 있으면 위젯 오늘 열 수 2·지금 선 갱신, 어제 미확인 목표 자동 확정(집중 1h01). 놓친 알림 2개 즉시 도착(정상) |
| TC-NF-09 | **결함 → 수정 → 통과** | 입력칸 예시 글자("2", "건")가 입력값과 같은 진한 색이라 값이 있는 것처럼 보임 → 테마 힌트 색 `soft`(디자인 가이드 1절) |
| TC-NV-11 | **결함 → 수정 → 통과** | 입력 중 탭을 넘겼다 돌아오면 키보드가 저절로 뜸 → 페이지 넘길 때 입력 커서 해제(04-m1 5.18절) |
| 미확인 | 기록 | TC-ON-02 직접 추가, TC-BS-03·05·17, TC-FB-04 끌어 놓기, TC-CH-03 미래 체크, TC-TT-03, TC-WF-02·03, TC-ST-01, TC-NF-08 성능(실제 폰) |
| 참고 | 기록 | 시계를 되돌린 시험 때문에 이 에뮬레이터 데이터는 "12/1까지 자동 확정 처리됨" 상태 — 실제 사용과 무관 |

### 2026-12-01 (6차) — 화면 소항목 마무리 (uiautomator 덤프로 확인)
| TC | 결과 | 메모 |
|---|---|---|
| TC-ON-02 | 통과 | 아무것도 안 고르면 [다음]이 넘어가지 않음, [+ 직접]으로 만든 카테고리는 선택된 채 2단계로(앱 데이터 초기화 후 확인) |
| TC-BS-03 | 통과 | 일반(수면): 목표/기록 선택 없이 시간 + "더보기(이름·메모)" + [기록하기] — 설계 5.5절과 같음 |
| TC-BS-05 | 통과 | 앱을 다시 연 뒤 시트에 "지난번처럼 목표로 시작했어요" |
| TC-BS-17 | 통과 | 시트 [+ 새 카테고리] → 만들면 시트에 바로 나타나고, 칩 길게 누르기 → "카테고리 고치기" |
| TC-FB-04 | 통과 | 미배치 칩을 길게 눌러 '중요·긴급X'로 끌어 놓으면 배치되고 트레이는 "모두 배치했어요" |
| TC-CH-03 | 통과 | 미래 날(5일) 눌러도 그대로, 오늘(1일) 체크 → 연속 1일 · 달성 1/1 |
| TC-TT-03 | 통과(자동) | 에뮬레이터 데이터로는 100% 초과를 만들기 어려워 위젯 테스트 추가(3h / 허용 2h → "150% ⚠") |
| TC-WF-02·03 | 통과 | 결과 1/2 → "미달성" 질문(왜 못 했나요?·목표를 채울 액션은?), 지난주 답변 펼침 → "지난 답변이 없어요" |
| TC-ST-01 | 통과 | 기록 단위 30분 → 빈칸 탭 시 17:00–17:30, 다시 1시간으로 되돌림 |
| 보류 | 기록 | TC-NF-08 스크롤 성능만 실제 폰 필요 — M7과 무관하게 폰 연결 때 확인 |

### 2026-12-01 (7차) — M7-1 입력 편의 (변경 DF·TO·WK·MF·CH + 공통 core/month·AutoSaveField → 전체 246 통과)
| TC | 결과 | 메모 |
|---|---|---|
| TC-DF-05·06 | 통과 | 12/1 적용할 것 "SLEEPEARLY" → [내일 할 일로] 두 번 → 12/2 할 일 1개("할 일 0/1") |
| TC-WK-08~10 | 통과 | 12/2 15시 목표 → 다음 주 Weekly 복사 아이콘 → "지난주 목표 1개를 이번 주로 복사할까요?" → [복사] → 수 목표 1h |
| TC-MF-09 | 통과 | 11월 Monthly FB "다음 달 환경" 입력 → 12월 Monthly focus 맨 위 "지난달 피드백 — 다음 달은? / 다음 달 환경 MORNING2H" |
| TC-CH-04·05 | 통과 | 11월 챌린지 RUN → 12월 "지난달 챌린지 가져오기 (1개)" → RUN 생김, 버튼 사라짐 |
| 참고 | 기록 | 첫 시도 때 빠른 시작 칩을 잘못 눌러 타이머가 켜짐 → [취소 (기록 안 함)]으로 기록 없이 끝냄(TC-TM-08 재확인) |

### 2026-12-02 (8차) — M7-2 통계 확장 (변경 SS, 마일스톤 단계 끝이라 전체 248 통과)
| TC | 결과 | 메모 |
|---|---|---|
| TC-SS-11~13 | 통과(자동) | 원인 빈도 정렬(횟수→시간→묶음 순), 집중·목표 제외, 기간 걸침은 겹친 분만 / 빈 안내 / 마지막 열 Q1 O·Q2 없음·Q3 X |
| TC-SS-12·14 | 통과(E) | SNS 낭비 + 원인 "환경:BED" → 통계 "환경 BED 1회 · 1시간", Weekly feedback Q1 O → 12월 1주 열 남색 점, 열 탭 → 12월 1주차 ⑥ Feedback |
| 결함(개발 중) | 수정 | 회고 추세 머리 설명이 길어 가로 넘침(위젯 테스트에서 발견) → 문구 줄임 |

### 2026-12-02 (9차) — M7-3 다크 모드 (공통 테마·DB 스키마 v4 → 전체 253 통과)
| TC | 결과 | 메모 |
|---|---|---|
| TC-NF-10·12·13, TC-ST-04 | 통과(자동) | 어두운 팔레트·ThemeData, 위젯 그림은 밝게, 주요 화면 어둡게 렌더(예외·overflow 없음), 모드 전환·저장·시스템 따라 |
| TC-NF-11 | 통과(자동) | v3 → v4 theme_mode 추가(기본 system), 옛 v1·v2 마이그레이션 테스트도 v4 기준으로 갱신 |
| TC-ST-04·TC-NF-13 | 통과(E) | 설정 > 화면 [어둡게] → 설정·오늘 보기·Weekly·Feedback 모두 어두운 색, 글자 잘 보임, 앱 상태 유지(탭 그대로) |
| 참고 | 기록 | 사용자 의견 "입력칸·피드백 화면이 밋밋함" → 개선안 시안 v3.4 작성, Q-18로 확인 요청(기획·디자인 변경이라 확인 후 반영) |

### 2026-12-02 (10차) — 피드백·입력칸 디자인 v3.4 (공통 위젯 AutoSaveField 변경 → 전체 256 통과)
| TC | 결과 | 메모 |
|---|---|---|
| TC-NF-14~16 | 통과(자동) | 줄 노트 칸(질문 위·밑줄 rule→pen·쓰는 중 tint-blue·저장 유지), 목표 카드 진행 막대 50%·미달성 자동 분기·Q1 도장 O 채움·저장, Daily 작성 점 ●○○·아이콘 |
| TC-NF-14~16 | 통과(E) | 밝게·어둡게 모두 Weekly feedback(요약 색 칸·목표 카드·질문 카드+도장), Daily(노란 메모지·날 카드 점·아이콘·오늘 꼬리표·미래 흐림), Tracker(줄 노트 칸) |
| 기존 테스트 갱신 | 기록 | ChoiceChip·"✓" 텍스트를 찾던 3개 테스트를 도장 키·작성 점으로, 입력칸 찾기를 "질문 글자 → 그 칸"으로 바꿈 |
| 참고 | 기록 | 에뮬레이터(swiftshader)가 두 번 강제 종료(exit 139) → `-gpu host`로 다시 켬. 전환 직후 캡처에서 일부 글자가 비어 보였으나 다시 찍으면 정상(그리기 타이밍) |

### 2026-12-02 (11차) — M7-4 인터랙티브 위젯 (공통 main·갱신기 변경 → 전체 264 통과)
| TC | 결과 | 메모 |
|---|---|---|
| TC-HW-08~13 | 통과(자동) | 오늘(지금/다음 목표·합계)·타이머(즐겨찾기·실행 중)·챌린지(3개·오늘 체크·연속일) 데이터, 버튼 처리(했어요·시작·전환·멈추기·체크 토글·오늘만·잘못된 요청 무시) |
| TC-HW-14 | 통과(E) | 위젯 목록에 오늘·타이머·챌린지 추가. 앱을 닫은 채: 챌린지 체크 → ✓·연속 1일, 타이머 [📚 공부] → "하는 중" + 경과 시간이 흐름(00:35 → 04:00) + 상시 알림, [멈추기] → 시작 버튼으로 돌아오고 알림 사라짐·오늘 위젯 집중 4m, 앱에서 02:00 목표 추가 → 위젯 "지금 02:00 – 03:00 📚 공부" + [✓ 했어요] → 목표 확정·집중 1h. 앱을 열면 같은 데이터(공부 ✓, RUN 1/1), 오늘 위젯 탭 → 오늘 보기 |
| 한계(설계대로) | 기록 | 위젯 합계는 이벤트(버튼·앱 변경) 때만 다시 계산 — 타이머가 도는 동안 오늘 위젯의 집중 합계는 멈춰 있음(경과는 타이머 위젯이 보여 줌) |

### 2026-12-02 (12차) — 남은 P1 4개: F-T08·F-N10·F-WG06·F-S04 (DB 스키마 v5·pubspec 의존성 변경 → 전체 278 통과)
- 명령: `flutter analyze` 0건, `flutter test` 278 통과, `flutter build apk --debug` 성공. 에뮬레이터 `time_tracker_api36`(GMT, 05:2x).

| TC | 결과 | 메모 |
|---|---|---|
| TC-TD-11·12 | 통과(A+E) | Weekly: 지난 요일·오늘 04시~지금의 미기록 구간 빗금, 미래 없음, 목표만 보기에서 숨김. 밝게·어둡게 둘 다 확인 |
| TC-NT-19~21 | 통과(A+E) | ④ Weekly 🔔 → [주간 계획 / 기록 체크인] 고르기 → P-05 시작·끝·간격. 설정 > 알림에서 켜면 `dumpsys alarm`에 11·13·…·21시 예약. 시작 04:00으로 바꾸고 04~05시 기록을 넣으면 06:00 예약이 빠짐(미래 기록은 세지 않음 — 설계대로) |
| TC-HW-15 | 통과(자동) | 주간 요약 그림: 제목·요일 7개·합계·막대 비례·크기 |
| TC-HW-16 | 통과(E) | 위젯 목록 "주간 요약 4×2" 추가 → 12월 1주차·화요일 집중/낭비 막대·오늘(수) 바탕·"집중 1h · 낭비 1h". 누르면 12월 1주차 Weekly |
| TC-ST-05~08 | 통과(자동) | 켜기·끄기 인증, 미지원 안내, 시작 잠금·해제, 60초 기준 복귀 잠금, 기기 잠금 없어지면 자동 해제·끔 |
| TC-ST-09 | 통과(E) | 기기 PIN 1234 설정 → [앱 잠금] 켜기 → 시스템 창 "타임트래커 잠금 해제 / 앱 잠금을 켜려면 확인해 주세요" → PIN → 켜짐. 홈 66초 → 복귀 → 자동 인증 창 → PIN → 다이어리. (인증 창은 보안 화면이라 스크린샷이 검게 나옴 — uiautomator로 확인) |
| 남음 | 미검증 | 실기기 지문 인증, 잠금 화면 [잠금 해제] 버튼 수동 탭(자동 테스트로만), TC-NF-08 |

### 2026-12-02 (13차) — M7-9 챌린지 4~5개 (구 Q-19, `MonthRepo.addChallenge` 반환형 변경 → 전체 280 통과)
- 명령: `flutter analyze` 0건, `flutter test` 280 통과, `flutter build apk --debug` 성공.

| TC | 결과 | 메모 |
|---|---|---|
| TC-CH-06 | 통과(A+E) | 12월 RUN·BOOK·WATER(3개) → 맨 아래 "+ 챌린지 추가 (3/5)" → STRETCH 저장 → 4번째 카드(31일 그리드), 버튼 "(4/5)". 자동: 0개면 버튼 없음, 5개면 숨김, 4번째 체크 |
| TC-CH-07·08 | 통과(자동) | 11월 5개·12월 2개 → 3개만 이월해 5개, 5개면 addChallenge null |
| TC-HW-17 | 통과(A+E) | 챌린지 위젯: RUN·BOOK·WATER + 오른쪽 아래 "외 1개" |

### 2026-12-02 (14차) — P2 기기 간 동기화 (구 Q-20, DB 스키마 v6·의존성 추가 → 전체 294 통과)
- 명령: `flutter analyze` 0건, `flutter test` 294 통과, `flutter build apk --debug` 성공. 에뮬레이터에 덮어 설치 → 기존 데이터가 v5→v6로 올라가며 sync_rows 채워짐(카테고리·블록·챌린지·피드백·알림·설정), 앱 정상.

| TC | 결과 | 메모 |
|---|---|---|
| TC-SY-01~03 | 통과(자동) | 추적 트리거(추가·수정·삭제·CASCADE·replace uid 유지·설정은 다이어리 값만), v5→v6 채움 |
| TC-SY-04~09 | 통과(자동) | 두 DB: 새 행·FK, 나중 수정 승리, 삭제 전파·되살림, 자기 참조, 기본 카테고리·같은 날 피드백·반복 목표 중복 없음, 기기별 설정·타이머 유지 |
| TC-SY-10·11 | 통과(자동) | MemoryRemote 왕복(파일 2개·같은 내용·안 바뀐 파일 다시 안 받음), 오류 시 실패·DB 그대로 |
| TC-SY-12 | 통과(A) / E 일부 | 자동: 연결 → 이메일·마지막 동기화·토스트·실패 안내. 에뮬레이터: 클라이언트 ID 없음 → "동기화 준비 안 됨" 표시 확인 |
| TC-SY-12 (E, 2차) | 일부 통과 | 웹 클라이언트 ID 넣은 릴리스 APK(서명 SHA-1 4b8a…b491 = 콘솔 등록값): [구글 계정 연결] → 구글 계정 추가 화면까지 정상(설정 오류 없음). 에뮬레이터에 계정이 없어 로그인은 실기기에서. 런처 이름 "하루칸" 확인 |
| 남음 | 미검증 | 실제 구글 로그인·드라이브 업로드(사용자 OAuth 설정 필요), 실기기 2대 체크리스트([03-real-device-checklist.md](03-real-device-checklist.md)) |

### 2026-12-02 (15차) — 실기기 피드백 1차 (공통 위젯 `showAppSheet` 변경 → 전체 297 통과)
- 명령: `flutter analyze` 0건, `flutter test` 297 통과, `flutter build apk --release` 성공. 에뮬레이터를 3버튼 내비게이션으로 바꿔 확인.

| TC | 결과 | 메모 |
|---|---|---|
| TC-NF-17 | 통과(A+E) | 3버튼 바: 입력 시트 [닫기]·[기록하기]가 바 위에 보임 (실기기 사진에선 가려졌음) |
| TC-BS-21 | 통과(A+E) → 변경 | 1차: 스티커 종류 점 → 사용자 피드백으로 종류별 묶음으로 바꿈(16차) |
| TC-WK-11 | 통과(A) | 일반 기록(수면) 이름이 Weekly 블록에 회색으로. 디자인 가이드 "일반은 이름 숨김" → 표시로 변경 |
| TC-BK-01 (변경) | 통과(E) | [백업 파일 만들기] → 시스템 파일 저장 창(Downloads) → SAVE → `time_tracker_20261202_0738.ttbak` 저장, [백업에서 복원] 창에 같은 파일이 보임 (공유 시트 → 내 저장장치로 통일) |
| 동기화 403 access_denied | 원인 안내 | 실기기 로그인 시 — OAuth 테스트 상태에서 계정이 테스트 사용자 목록에 없을 때 나는 오류(코드 문제 아님) |

### 2026-12-02 (16차) — 입력 시트 카테고리 종류별 묶음 (사용자 피드백)
- 명령: `flutter analyze` 0건, `flutter test` 297 통과, `flutter build apk --release` 성공.

| TC | 결과 | 메모 |
|---|---|---|
| TC-BS-21 | 통과(A+E) | "무엇을 할까요?" 아래 "● 집중"(공부) / "● 낭비"(SNS) 머리로 나뉘어 보임, 범례 줄·스티커 점 제거. 일반 묶음은 자동 테스트로 확인(에뮬레이터엔 일반 카테고리 없음) |

### 2026-12-02 (17차) — 첫 실행 "이전 기록 불러오기" (사용자 지시)
- 명령: `flutter analyze` 0건, `flutter test` 299 통과, `flutter build apk --release` 성공. 에뮬레이터 앱 데이터 초기화(`pm clear`, 테스트 데이터) 후 첫 실행 확인.

| TC | 결과 | 메모 |
|---|---|---|
| TC-SY-13 | 통과(A) / D 남음 | 원격(다른 기기: 기본 카테고리·주 시작 월요일·기록 1·기본 알림) → [구글 계정으로 불러오기] → 첫 설정 없이 시작, 카테고리·주 시작·기록 같음, 알림 두 벌 아님. 실제 구글 로그인은 실기기에서 |
| TC-SY-14 | 통과(A+E) | 원격 비면 안내 후 1단계, [이전]으로 돌아와 [처음 시작하기] → 1단계. 에뮬레이터: "이미 하루칸을 쓰고 있나요?" 화면 → [처음 시작하기] → "1 / 3 내 시간 분류 만들기"(이전 버튼 있음) |

### 2026-12-02 (18차) — 로고 확정 → 앱 아이콘·알림 아이콘 (Android 리소스 변경 = 전체 검증)
- `flutter analyze` 0건, `flutter test` 299개 통과, 릴리스 빌드 성공(`dist/harukan-1.0.apk`).
- E: 에뮬레이터 앱 목록에 초록 원 안 달력 로고 + "하루칸" 표시(첫 시도 70dp는 원에 잘려 52dp로 줄임).
- APK 리소스에 `drawable/ic_stat_harukan`(알림 작은 아이콘) 남아 있음 확인(`res/raw/keep.xml`). 실제 알림 표시 모양은 폰에서 알림이 올 때 확인.

### 2026-12-02 (19차) — 내부 테스트 배포 준비 (설계 21, Android 빌드 설정·버전 변경 = 전체 검증)
- `flutter analyze` 0건, `flutter test` 299개 통과, `key.properties` 없이 릴리스 APK 빌드 성공(디버그 키로 대신 서명) — C1.
- 스토어 자료 `docs/store/`: 짧은 설명 43자(≤80), 아이콘 512×512, 그래픽 1024×500, 스크린샷 5장 1080×2160(2:1 제한 — 상태 표시줄·제스처 바 잘라냄) — C3. 스크린샷은 예시 데이터 백업을 에뮬레이터에서 [백업에서 복원]으로 넣어 찍음(복원 흐름 TC-BK도 함께 통과).
- C2 통과: `key.properties` 넣은 뒤 `flutter build appbundle` 성공(72.6MB), `keytool -printcert -jarfile` 결과 업로드 키(SHA-1 `BB:CE:3F:8F:…:F9:2A`, 디버그 키 아님)로 서명. `dist/harukan-1.0.0+1.aab`.
- C4(내부 테스트 설치·구글 로그인)는 사용자가 Play Console에서 — D.

### 2026-12-02 (20차) — 개인정보처리방침 점검·앱 안 처리방침·자동 백업 제외 (설계 21 4-1절, 매니페스트 변경 = 전체 검증)
- `flutter analyze` 0건, `flutter test` 302개 통과, 릴리스 APK·AAB 빌드 성공.
- TC-ST-10 통과(A+S+E): 원본 md ↔ 앱 본문·웹 HTML 12절 일치 테스트, 설정 > 앱 정보 > [개인정보처리방침] 화면. 병합 매니페스트 `allowBackup=false`·`fullBackupContent=false`·`dataExtractionRules`. 에뮬레이터: 처리방침 화면 1~12절 보임.
- TC-BK-05 통과(A): 복원하면 기기 ID 새 값, `seen:*`·`last_sync_at` 삭제, 계정·기록 유지.
- 남음: 처리방침 11절 `[개발자 이름]`·`[연락처 이메일]` 채운 뒤 생성기 재실행·AAB 다시 빌드.

### 2026-12-03 (21차) — 구글 연결 실패 원인 표시 (실기기 피드백: 스토어 설치본에서 "구글 계정을 연결하지 못했어요")
- `flutter analyze` 0건, `flutter test` 304개 통과, AAB `1.0.0+2` 빌드·업로드 키 서명 확인(`dist/harukan-1.0.0+2.aab`).
- TC-SY-15 통과(A): 로그인 예외 → 창 `sync-error`에 원인 안내 + 오류 코드, [확인] 후 연결 안 된 상태.
- 원인 추정: Play 앱 서명 키 SHA-1 미등록 또는 반영 대기(설계 21 3절). 실기기 결과로 확정 — D.
- (2026-12-03 실기기 D) 스토어 설치본 2대 모두 `canceled: [16] Account reauth failed` → 서명된 범용 APK의 실제 SHA-1(`84:5C:…:30:47`)로 Android 클라이언트를 고치자 구글 계정 연결 성공. TC-SY-15 오류 코드 창으로 원인을 찾음.

### 2026-12-03 (22차) — 오늘 타임라인 위젯·주간 위젯 이름·자동 동기화 (설계 22, Android 위젯 추가 = 전체 검증)
- 명령: `flutter analyze` 0건, `flutter test` 308 통과, `flutter build apk --debug`·`flutter build appbundle`(1.0.0+3, 업로드 키 서명 확인) 성공.

| TC | 결과 | 메모 |
|---|---|---|
| TC-HW-18 | 통과(자동) | 오늘 타임라인 데이터·그림(제목·합계·이름·두 줄 눈금·줄 경계 나눔·겹친 목표 이름 생략·지금 선·크기) |
| TC-HW-19 | 통과(E) | 위젯 목록 "오늘 타임라인 4×4" 추가 → 12월 3일 (목), 집중 1h30·낭비 1h, 식사·멍때림·독서·수면 이름, 목표 "러닝 5km"·"토익 LC"는 기록과 겹쳐 이름 없음, 15:00–17:30 "보고서 마감"이 두 줄에 나뉨, 13:47 지금 선. Weekly 탭에 있다가 위젯을 누르면 오늘 보기. 주간 타임테이블 위젯에 블록 이름(긴 이름은 줄바꿈) |
| TC-HW-20 | 통과(자동) | 주간 위젯 이름: 2시간 "보고서"·겹침 없는 목표 보임, 30분·겹친 목표 없음 |
| TC-SY-15·16 | 통과(자동) | 30초 간격 자동 동기화, 인증 실패 시 3초 뒤 재시도 |
| 남음 | 미검증(D) | 실기기 두 대: B를 열면 A의 변경이 자동으로 들어오는지(설계 22 C6) |

### 2026-12-03 (23차) — 앱이 꺼져 있을 때 동기화 (설계 23, 의존성·매니페스트 변경 = 전체 검증)
- 명령: `flutter analyze` 0건, `flutter test` 315 통과, `flutter build apk --debug`·`flutter build appbundle`(1.0.0+4, 업로드 키 서명 확인) 성공.

| TC | 결과 | 메모 |
|---|---|---|
| TC-SY-17 | 통과(자동) | 체크인 15:00·17:00 → 14:58, 14:59엔 16:58, 체크인 없으면 없음 |
| TC-SY-18 | 통과(자동) | 연결 시 첫 체크인 2분 전 알람, 미연결·체크인 끔이면 취소 |
| TC-SY-19 | 통과(자동) + E(일부) | 자동: B의 13–14 기록 받고 15:00 체크인 빠짐 / 미연결·인증 실패·30초 안. 에뮬레이터(임시 계정 값·체크인 30분 간격): 앱 프로세스를 끈 상태에서 17:58:00 정확한 알람으로 배경 isolate 실행 → 배경 인증 실패(가짜 계정) → 재예약, 다음 알람 18:28 |
| TC-SY-20 | 통과(자동) + E | 연결된 채 시작하면 WorkManager 주기 작업 등록·즉시 1회 실행(배경 isolate 정상) |
| 수정 | — | 에뮬레이터에서 발견: 정확한 알람 권한이 없으면 알람 플러그인이 예외 없이 건너뜀 → 권한을 먼저 확인해 정확/대략 선택(대략 알람 등록 확인) |
| 남음 | 미검증(D) | 실기기 두 대: 실제 구글 계정으로 배경 인증·받기, B 기록 후 A 체크인 알림이 오지 않는지(설계 23 C7) |
- 보안(변경분, workflow 7절, 2026-12-03 추가 검토 — 메인 세션 + `code-reviewer` 병렬 독립 검토: 높음 0·중간 0·낮음 4, 메인 판단 6개 모두 확인):
  - 인증·토큰: 배경 인증은 이미 허용된 `drive.appdata` 토큰만 묻지 않고 받음(`promptIfUnauthorized: false`), 토큰은 메모리에만 있고 저장하지 않음. 연결 끊기 시 계정 값이 지워져 배경 동기화가 원격을 건드리지 않음(TC-SY-19 미연결), 구글 쪽 권한을 철회하면 토큰을 못 받아 건너뜀 → 문제 없음.
  - 로그: 새 `debugPrint` 10건 모두 오류 문구·받은 개수만, 토큰·이메일·기록 내용 없음(에뮬레이터 logcat 확인) → 문제 없음.
  - 매니페스트: 새 알람 서비스·수신기 `exported=false`. 릴리스 병합 매니페스트에서 외부 공개는 런처 화면 외에 모두 시스템 권한 보호(BIND_JOB_SERVICE·DUMP·BIND_REMOTEVIEWS 등). 새 권한 WAKE_LOCK·FOREGROUND_SERVICE(_SHORT_SERVICE)는 배경 작업에 필요 → 문제 없음.
  - 동시 접근: 합치기는 트랜잭션 안에서 `applying` 표시(다른 연결에 보이지 않음), `busy_timeout` 5초로 앱 쓰기는 대기 → 데이터 손상 없음.
  - 개인정보처리방침: 백그라운드 동기화 시점·권한 문구 반영됨(시행일 2026-12-03). 데이터 보안 답안은 수집·공유 항목이 그대로라 변경 없음.
  - 낮음 → 수정: 배경 로그가 예외 원문을 그대로 찍음(구글·드라이브 예외에 요청 URL·계정 정보가 섞일 수 있음) → `briefError`로 종류 + 앞 200자만. 수정 후 analyze 0, SY 테스트 24 통과.
  - 낮음 → 허용: 연결 끊기 순간 이미 돌고 있던 배경 동기화 1회는 끝까지 올림(본인 드라이브 앱 폴더, 다음부터 멈춤) / 재부팅 뒤 직전 알람은 주기 작업·앱 실행 때 다시 걸림(설계 23 5절) / 이전 버전 출시 노트 문구는 기록이라 그대로.
  - 미확인(범위 밖): 앱 업데이트로 스키마가 오른 직후 배경 isolate가 먼저 DB를 열면 마이그레이션이 배경에서 돎 — 이번 변경은 스키마 변경 없음, 다음 스키마 변경 때 확인.


### 2026-12-03 (24차) — 앱 전체 보안 검토 반영 (설계 24, `main.dart` 변경 = 전체 검증)
- 전체 검토: `code-reviewer` 4개 영역 병렬(A 인증·동기화, B 백업·복원·CSV, C 외부 진입점·안드로이드, D 잠금·노출·로그·방침) → 메인 세션이 코드로 사실 확인 → 설계 24 2절 수정, 결정 필요 5건은 Q-22~Q-26.
- 명령: `flutter analyze` 0건, `flutter test` 327 통과, `flutter build apk --debug` 성공·에뮬레이터 설치.

| TC | 결과 | 메모 |
|---|---|---|
| TC-SC-01 | 통과(자동) | 주입 열 이름·`id`·settings `app_lock`·`theme_mode`는 버림, `day_start_hour`는 반영 |
| TC-SC-02 | 통과(자동) | 필수값 null 행만 skipped 1, 설정 삭제 무시, 미래 시각 → now+1일 |
| TC-SC-03 | 통과(자동) | 손상·20MB 초과 파일 건너뜀(seen 없음), 내 파일 올라감, 실패 뒤 다시 시도해도 새 기록 수정 시각 유지 / 압축 폭탄 거부 |
| TC-SC-04 | 통과(자동) | 예외 종류만 (`StateError`, `ClientException`) |
| TC-SC-05 | 통과(자동) + E | 자동: 앱 isolate에서 상태 바꾸는 버튼 8종 무시, 탭·쓰기·전환만 이동. 에뮬레이터: **수정 전 빌드**에 `am start … -a SELECT_FOREGROUND_NOTIFICATION --es actionId check --es payload challenges:20261203:2` → 챌린지 2 오늘 체크가 생김(재현). **수정 빌드**에 같은 신호(챌린지 3) → 체크 없음, 앱은 정상(오늘 보기) |
| TC-SC-06 | 통과(자동) | 9999…·13월·7자리·2/30·1999년 → 날짜 없음, 위젯 uri `abc`·`20261399` → 페이지만 |
| TC-SC-07 | 통과(자동) | 인증 확인 예외 → 지원됨(잠금 유지), false면 false |
| TC-SC-08 | 통과(자동) | 악성 트리거·뷰 제거, 지운 동기화 트리거 복구, applying 0, 앱 잠금 유지, 카테고리 그대로 / 추적 표 하나가 빠진 백업도 쓰기 됨 |
| TC-SC-09 | 통과(자동) | user_version 0 거부, 복원 3번 → 직전 사본 최신 2개(예전 이름 파일 삭제) |
| TC-SC-10 | 통과(자동) | `=`·`+`·`-`·`@`·탭 앞 `'`, 숫자 칸 그대로 |
| 기존 테스트 수정 | — | TC-SY-09: 받은 시각 2100년을 기준 시각 5000(1970년)으로 합치던 테스트 → 새 상한(now+1일)에 걸려 기준 시각을 2100년으로 맞춤(실제 앱은 현재 시각 기준이라 해당 없음) |
- 보안(변경분, workflow 7절 — `code-reviewer` 병렬 재검토: 중요 0·낮음 3, 3건 모두 코드로 확인 후 수정):
  - 낮음 → 수정: 잠금 켠 상태에서 v5 이전 백업 복원 시 잠금 열이 없어 복원 실패 → 열이 있을 때만 켬(한계: 그 경우 복원 뒤 다시 켬, 설계 24 2.6절).
  - 낮음 → 수정: `sync_meta`만 있고 `sync_rows`가 빠진 백업에 동기화 트리거를 만들면 모든 쓰기 실패 → 둘 다 있을 때만(보강 테스트 추가).
  - 낮음 → 수정: 합치기 삭제 단계가 행 보호 밖 → 삭제도 행마다 SAVEPOINT.
  - 확인(문제 없음): 표 이름은 상수 목록만·값은 모두 바인딩, SAVEPOINT 순서·메모리 맵 일관성, 크기 상한, 로그는 예외 종류만(`debugPrint`는 `log.dart`와 고정 문구 1곳), 앱 isolate에서 `handleNotifyAction` 호출 없음·`launchResponse`는 이동만, 위젯 버튼은 오늘 날짜만, 잠금이 풀리는 길은 "기기 잠금 없음 확실"·인증 성공뿐, 복원 파일의 남은 SQL 경로(CHECK·DEFAULT·인덱스 식·마이그레이션)는 내장 함수·앱 고정 SQL뿐.
  - 개인정보처리방침: 3절에 "복원 직전 데이터 사본(최근 2개)을 앱 저장 공간 안에" 추가, 앱 본문·웹 공개본 다시 생성.

### 2026-12-03 (25차) — 보안 검토 결정 반영 (설계 25, 구 Q-22~Q-26 / 의존성·Android 빌드 설정·`main.dart` 변경 = 전체 검증)
- 명령: `flutter analyze` 0건, `flutter test` 333 통과, `flutter build apk --debug` 성공·에뮬레이터 설치.

| TC | 결과 | 메모 |
|---|---|---|
| TC-SC-11 | 통과(자동) | 암호화 왕복, 틀린 비밀번호·머리 1바이트 조작·암호문 손상 → 비밀번호 오류, 반복 수 0·범위 밖 → 형식 오류, 표지 없는 예전 평문 백업은 평문으로 인식 |
| TC-SC-12 | 통과(자동) | 내보내기 창: 3자·두 칸 불일치면 [암호화해서 저장] 꺼짐, "비밀번호가 서로 달라요" / 복원 창: 한 칸, 비우면 꺼짐 |
| TC-SC-13 | 통과(자동) | 연결 끊기 = 권한 철회 1회, 철회가 실패해도 계정 지워짐 |
| TC-SC-14 | 통과(자동) | 다른 계정 연결 → `seen:*`·`last_sync_at`·`first_zeroed` 지움, 같은 계정 → 유지, 예전 연결은 `last_account` 채움 |
| TC-SC-15 | 통과(자동) | 범위 밖(`day_start_hour` 24·문자열 '5', `week_start` 0, `grid_minutes` 45, `background` 'x', `long_timer_minutes` 0, `auto_confirm_plan` 2) 설정 행은 건너뜀, 범위 안은 반영 |
| TC-SC-16 | 통과(S) | `key.properties`를 잠시 치운 채 `flutter build apk --release` → "key.properties가 없어 release 빌드를 만들 수 없어요"로 실패, 파일 원위치 확인 / debug 빌드 성공 |
| E 내보내기 | 통과 | 설정 → [백업 내보내기] → 비밀번호 창(안내 문구·두 칸) → 저장 3초 안. `Download/time_tracker_20261203_1034.ttbak` 앞 8바이트 `HRKNENC1`, 반복 수 600000, 앱 캐시에 평문 사본 없음 |
| E 복원 | 통과 | 첫 시도: 틀린 비밀번호에 창이 다시 뜨지 않음 → 안드로이드 네이티브 AES-GCM이 태그 불일치를 `PlatformException`으로 돌려주는 경우도 비밀번호 오류로 바꾸게 수정(`backup_crypto.dart`). 수정 빌드: [백업에서 복원] → 10:34 백업 → `wrong999` → "비밀번호가 맞지 않아요" 토스트 + 창 다시 → 맞는 비밀번호 → 확인 창 → [복원] → "복원했어요" → 다시 실행하면 복원한 데이터로 열림. 끝난 뒤 앱 캐시에 `restore_*.sqlite`·`file_picker` 임시 파일 없음 |
- 보안(변경분, workflow 7절 — `code-reviewer` 병렬: 중요 0·낮음 5, 코드로 확인 후 반영):
  - 낮음 → 사실 아님: "`FlutterCryptography.enable()`을 부르지 않아 순수 Dart로 돈다" → `cryptography_flutter`는 `dartPluginClass`로 자동 등록됨(설계 25 2.2절에 적음). 에뮬레이터에서 60만 회 암호화가 3초 안.
  - 낮음 → 수정: 읽을 때 반복 수 상한 5,000,000 → 2,000,000.
  - 낮음 → 수정: 앱이 도중에 죽으면 평문 임시 사본이 캐시에 남음 → 앱 시작 때 `cleanStaleBackupTemps`로 지움.
  - 낮음 → 문서: 다른 계정의 백업을 복원하면 다음 연결 때 한 번 처음 연결처럼 동기화(데이터 손실 없음) — 설계 25 3절.
  - 낮음 → 확인만: 복원 비밀번호 시도 횟수 제한 없음(PBKDF2 비용이 막음, 조치 불필요) / release 차단 작업 이름 → TC-SC-16으로 실제 실패 확인.
  - 확인(문제 없음): salt·nonce 매번 `Random.secure()`, 머리를 AAD로 묶음, 비밀번호·키는 저장·로그 없음, 임시 사본은 모든 경로에서 `finally` 삭제, 오류 문구는 예외 종류만, 설정 값 검증은 행 SAVEPOINT 안, 개인정보처리방침 3·6절 = 실제 동작.

### 2026-12-09 (26차) — Play 내부 테스트 업로드 스크립트 (설계 26, 앱 코드 변경 없음 = RL만)
- 명령: `python -m unittest tool/test_play_upload.py` 13 통과, `python tool/play_upload.py`(미리 보기) 종료 코드 0, `flutter analyze` 0건.

| TC | 결과 | 메모 |
|---|---|---|
| TC-RL-01 | 통과(자동) | `--track` 옵션 없음(인자 오류), 트랙 읽기·갱신 경로 모두 `/tracks/internal` |
| TC-RL-02 | 통과(자동) | `harukan-1.0.0+3.aab` + pubspec `+4` → 종료 코드 2 |
| TC-RL-03 | 통과(자동) | `UPLOAD.RSA` 없는 AAB·없는 파일 → 2 |
| TC-RL-04 | 통과(자동) | 항목 없음·노트 501자·빈 노트·출시명 51자 → 2 |
| TC-RL-05 | 통과(자동) | 실제 listing에서 `1.0.0 (4)` 출시명·노트(280자) 읽음 |
| TC-RL-06 | 통과(자동) + S | 키 없이 미리 보기 0(네트워크 호출 없음), `--upload`는 2. 실제 `dist/harukan-1.0.0+4.aab`로 미리 보기 통과 |
| TC-RL-07 | 통과(자동) | 순서 insert→tracks.get→upload→update(draft, ko-KR)→commit, `--rollout`=completed / 같은 코드 → 업로드 전 멈춤+편집 삭제 / upload·update·commit 500·sha256 불일치·Ctrl+C → 편집 삭제 / 키 내용·예외 메시지 출력 없음(종류만) / 트랙 404 → 빈 트랙 |
| TC-RL-08 | 미검증(D) | 사용자 서비스 계정 설정 뒤 첫 업로드에서 확인 |
- 보안(변경분, workflow 7절 — `code-reviewer` 병렬: 중요 0·낮음 5, 코드로 확인 후 모두 반영):
  - 낮음 → 수정: AAB를 파일 객체로 보내 토큰 갱신 재전송 때 빈 본문 → 바이트로 보냄.
  - 낮음 → 수정: Ctrl+C에는 편집이 안 지워짐 → `BaseException`에서도 삭제.
  - 낮음 → 수정: 첫 업로드 때 트랙 읽기 404로 막힐 수 있음 [추정] → 404는 빈 트랙.
  - 낮음 → 수정: 올라간 AAB sha256 미확인 → 응답에 있으면 로컬과 비교.
  - 낮음 → 수정: `.gitignore`가 `service_account.json`·`sa-key.json`을 못 잡음 → `*service*account*.json`·`sa-key*.json`. 구글 기본 이름(`<프로젝트>-<해시>.json`)은 이름으로 못 잡으므로 git.md 내용 grep(`private_key_id`·`"type": "service_account"`)이 두 번째 방어선.
  - 확인(문제 없음): 키·토큰·서비스 계정 이메일 출력 없음, 트랙·패키지 상수(프로덕션 경로 없음), HTTPS 상수 주소만, 모든 요청에 시간 제한, 미리 보기는 키를 열지 않고 `google.*`도 불러오지 않음.

### 2026-12-09 (27차) — 업로드 도구 공용화 (설계 27, 앱 코드 변경 없음 = RL만)
- 명령: `python ~/.claude/skills/play-upload/scripts/test_play_upload.py` 14 통과, 하루칸 미리 보기(`--project .`) 종료 코드 0, `flutter analyze` 0건.

| TC | 결과 | 메모 |
|---|---|---|
| TC-RL-01~04·06~07 | 통과(자동) | 설계 26 테스트를 설정 파일 기반으로 옮김(`app/` 아래 pubspec인 앱 구조로 실행) |
| TC-RL-05 | 통과(S) | 하루칸 `play-upload.json`으로 1.0.0 (4) 출시명·노트 280자, 실제 AAB 매니페스트 패키지 대조 통과, 키 파일 이름 `play-publisher.json (없음)` 표시 |
| TC-RL-09 | 통과(자동) | 설정 없음·JSON 오류·`track` 키·필수 키 없음·`../`·절대 경로·패키지 형식·키가 저장소 안·`language` 형식 → 2 |
| TC-RL-10 | 통과(자동) | 매니페스트 패키지 다름 / 설정 이름이 실제 이름의 앞부분 → 2 |
| TC-RL-08 | 미검증(D) | 사용자 서비스 계정 설정 뒤 |
- 보안(변경분, `code-reviewer` 재사용: 중요 0·낮음 4, 코드로 확인 후 반영):
  - 낮음 → 수정: 설정의 키가 다른 앱 키를 가리켜도 안 보임 → 미리 보기에 키 파일 이름 표시, SKILL.md 확인 항목에 추가.
  - 낮음 → 수정: `language` 형식 검사 없음 → 언어 태그 형식만 받음.
  - 낮음 → 문서: `--aab`·`--key`는 사용자가 고른 값이라 저장소 제한 없음 / 매니페스트 대조는 보조 점검(Play 서버가 최종 거부) — 설계 27 3절.
  - 확인(문제 없음): 설정 경로 `..`·심볼릭 링크·드라이브 문자·UNC 탈출 차단, 저장소 안 키 거부(상대·절대·대소문자), 패키지 정규식으로 URL 주입 불가, 트랙 설정 불가, 미리 보기 네트워크·키 열기 없음, SKILL.md에 매 업로드 확인·키 비접근 명시.
