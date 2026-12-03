# 설계 02. 데이터 모델 (Drift 스키마 v1)

> 근거: [08-tech-roadmap.md](../planning/08-tech-roadmap.md) 2절, [04-feature-spec.md](../planning/04-feature-spec.md). 작성 2026-11-30.
> 표기: `int` 시각 = UTC epoch ms, `dateKey` = 로컬 날짜 `yyyymmdd` 정수, `monthKey` = `yyyymm`, `weekKey` = 그 주 시작일의 `dateKey`. 굵게 = 기본키.

## 1. 공통·설정

### settings (한 행, id = 1)
| 컬럼 | 타입 | 기본 | 설명 |
|---|---|---|---|
| **id** | int | 1 | 고정 |
| day_start_hour | int | 4 | 하루 시작 시각(0~23) |
| week_start | int | 7 | 주 시작 요일 (Dart `DateTime.weekday`: 1=월 … 7=일) |
| grid_minutes | int | 60 | 기록 단위 (60/30/10) |
| auto_confirm_plan | bool | true | 목표 자동 확정 (F-T11) |
| last_entry_kind | text | 'plan' | 최근 입력값 = 목표/기록 기본값 (`plan`/`actual`) |
| background | text | 'plain' | 속지 (`plain`/`dot`/`line`) |
| long_timer_minutes | int | 180 | 장시간 타이머 경고 |
| onboarded | bool | false | 첫 실행 설정 완료 여부 |

### categories
| 컬럼 | 타입 | 제약 |
|---|---|---|
| **id** | int | autoincrement |
| name | text | 1~20자 (SQL CHECK `length(name) BETWEEN 1 AND 20`) |
| type | text | `focus` / `waste` / `neutral` |
| color | int | ARGB |
| icon | text? | 이모지. null이면 이름 첫 글자 표시 |
| is_favorite | bool | 빠른 시작 노출 (최대 4개는 앱 로직) |
| sort_order | int | |
| archived | bool | 삭제 대신 보관 |
| created_at | int | |

## 2. 시간 기록

### time_blocks — 목표(`plan`)와 기록(`actual`)을 한 테이블에
| 컬럼 | 타입 | 제약·설명 |
|---|---|---|
| **id** | int | autoincrement |
| kind | text | `plan` / `actual` |
| category_id | int | → categories.id |
| title | text? | |
| start_at | int | |
| end_at | int | `end_at > start_at` (CHECK) |
| note | text? | |
| tags | text? | JSON 배열 (낭비 원인 칩) |
| plan_status | text? | kind=plan만: `pending`/`done`/`skipped`/`auto` (CHECK `kind = 'plan' OR plan_status IS NULL`) |
| plan_block_id | int? | → time_blocks.id. kind=actual이 목표에서 생성됐으면 그 목표 id |
| recurrence_id | int? | → recurrences.id |
| created_at / updated_at | int | |
- 인덱스: `(start_at)`, `(kind, start_at)`.
- 규칙(앱 로직, M1): `kind=plan`은 category.type=`focus`일 때만 허용.
- 자정·04시를 넘는 블록은 한 행으로 저장, 표시할 때 논리적 날짜로 나눈다.

### recurrences — 반복 목표 규칙
| **id** | rule (`daily`/`weekdays`/`weekly`) | weekday_mask int (비트: 월=1 … 일=64) | start_minute int (하루 시작 기준 분) | duration_minutes int | category_id | title? | until_date_key int? |

### running_timer (최대 한 행, id = 1)
| **id** | category_id | title? | started_at | plan_block_id? |

## 3. 월간 (monthKey 기준)

### months
| 컬럼 | 설명 |
|---|---|
| **month_key** | yyyymm |
| time_slots (text, JSON) | Step 5 시간대 복수 선택 |
| time_slot_custom, place | text? |
| plan_start_minute, plan_end_minute | int? (Step 5 ○시~○시) |
| daily_minutes, weekly_minutes | int? (매일/일주일 N시간) |
| smart_text, smart_parent_goal | text? |
| smart_s, smart_m, smart_a, smart_r, smart_t | bool |

### focus_board_items
| **id** | month_key | text | quadrant text? (`ui` 중요·긴급 / `in` 중요 / `un` 긴급 / `nn` 둘 다 아님) | sort_order |

### monthly_goals
| **id** | month_key | text | rank (1~5) | is_focus bool | source_item_id? (→ focus_board_items.id) | target_value real? | unit text? | result_value real? | deadline_date_key int? |

### action_items — Step 6
| **id** | month_key | kind (`todo`/`obstacle`) | text | est_minutes int? | sort_order |

### week_plan_texts — 주간 계획 1~5주
| **month_key** | **week_index** (1~5) | text |

### challenges / challenge_checks
| challenges: **id** | month_key | title (1~40자, SQL CHECK) | sort_order |
| challenge_checks: **challenge_id** (→ challenges.id) | **date_key** |

### calendar_notes
| **id** | date_key | kind (`memo`/`event`) | text | start_at? | end_at? |

## 4. 주간·일간

### weeks
| 컬럼 | 설명 |
|---|---|
| **week_key** | 주 시작일 dateKey |
| month_key, week_index | 소속 월·주차 (목요일 규칙) |
| weekly_focus, unit | text? |
| target_value, result_value | real? |
| memo, free_memo | text? (Memo, 회색 박스) |
| target_focus_minutes, waste_limit_minutes | int? (null이면 월 설정에서 계산) |

### time_tracker_reviews
| **week_key** (FK 없음, 7절) | focus_note | waste_reason | env | peak_hour | person | medium | emotion | fix_env | fix_time | fix_person | fix_remove | fix_emotion | next_week_apply | (모두 text?) |

### todo_items
| **id** | date_key | text | done bool | sort_order | carried_from_id int? (→ todo_items.id) | remind_at int? |

### daily_feedbacks
| **date_key** | observed | apply | gratitude (text?) |

### feedbacks — 주간·월간 피드백 공통
| 컬럼 | 설명 |
|---|---|
| **id** | |
| scope / period_key | `week`+weekKey 또는 `month`+monthKey, UNIQUE(scope, period_key) |
| goal_text, result | text? |
| achieved | bool? |
| success_principle, fail_cause, fix_action | text? |
| q1_mark, q2_mark, q3_mark | text? (`O`/`T`(△)/`X`) |
| q1_reflect, q1_next, q2_…, q3_… | text? |
| free_note | text? |

## 5. 알림

### reminders
| 컬럼 | 설명 |
|---|---|
| **id** | |
| type | `write_daily`, `write_weekly`, `plan_week`, `goal_month`, `feedback_month`, `time_plan`, `checkin`, `block`, `challenge`, `todo`, `custom` |
| page | 소속 페이지 (`today`,`weekly`,`daily_fb`,`tracker`,`weekly_fb`,`focus_board`,`monthly_focus`,`calendar`,`challenges`,`monthly_fb`) |
| target_id | int? (블록·챌린지·할 일 id) |
| rule | text (JSON: 반복·시각·오프셋) — 형식은 M3 설계에서 확정 |
| enabled | bool |
| message | text? |

## 6. 마이그레이션
- `schemaVersion = 1`. 이후 변경은 Drift `MigrationStrategy`의 `onUpgrade`로 단계별 추가.
- 첫 생성 시 `settings` 기본 행 1개를 넣는다. 카테고리는 넣지 않는다(첫 실행 설정에서 사용자가 고름, F-T06).

## 7. 참조·삭제 정책 (2026-11-30 M0 리뷰 반영)
`PRAGMA foreign_keys = ON`. 참조마다 삭제 동작을 정한다.

| 참조 | ON DELETE | 이유 |
|---|---|---|
| *.category_id → categories | NO ACTION (거부) | 카테고리는 삭제하지 않고 `archived`로 보관. 기록이 남아 있으면 지울 수 없어야 함 |
| time_blocks.plan_block_id → time_blocks | SET NULL | 목표를 지워도 기록은 남음 |
| time_blocks.recurrence_id → recurrences | SET NULL | 반복 규칙을 지워도 이미 만든 블록은 남음 |
| running_timer.plan_block_id → time_blocks | SET NULL | 타이머는 계속 |
| monthly_goals.source_item_id → focus_board_items | SET NULL | Focus board 항목을 지워도 월 목표는 남음 |
| todo_items.carried_from_id → todo_items | SET NULL | 원래 할 일을 지워도 이월된 할 일은 남음 |
| challenge_checks.challenge_id → challenges | CASCADE | 챌린지를 지우면 체크도 의미 없음 |
| time_tracker_reviews.week_key | FK 없음 | daily_feedbacks처럼 기간 키만으로 저장. weeks 행이 아직 없어도 회고를 쓸 수 있어야 함 |

## 8. 기타 결정
- Dart 데이터 클래스 이름은 Flutter 클래스와 겹치지 않게 한다: `categories` → `CategoryEntry`, `feedbacks` → `FeedbackEntry` (Flutter의 `Category`, `Feedback`과 충돌 방지).
- 문서에 기본값이 없는 bool·정렬 컬럼은 `false` / `0`, `recurrences.weekday_mask` = 0, `reminders.enabled` = true.

## 9. 스키마 v2 (2026-12-01, M1)
`schemaVersion = 2`. `onUpgrade`에서 v1 → v2는 아래 컬럼을 `addColumn`으로 추가한다. 근거: [04-m1-weekly.md](04-m1-weekly.md) 3절.

| 테이블 | 컬럼 | 타입 | 기본 | 설명 |
|---|---|---|---|---|
| settings | auto_confirmed_through | int? | null | 목표 자동 확정을 마친 마지막 논리적 날짜(dateKey) |
| settings | todo_prompted_date | int? | null | 어제 미완료 할 일 가져오기를 물어본 날(dateKey) |
| recurrences | start_date_key | int | 0 | 반복 시작 날짜(dateKey) |
| recurrences | generated_until | int? | null | 목표 블록을 만들어 둔 마지막 날짜(dateKey) |
| recurrences | note | text? | null | 반복 목표 메모 (이후 회차에도 넣음) |

- `time_blocks.tags` 형식: JSON 배열, 원소는 `"묶음:값"` (묶음 = `env` 환경 / `person` 사람 / `medium` 매개체 / `emotion` 감정). 예: `["env:침대","emotion:피곤"]`.

## 10. 스키마 v3 (2026-12-01, M3)
`schemaVersion = 3`. 근거: [06-m3-notifications.md](06-m3-notifications.md) 3절.

| 테이블 | 변경 | 기본 | 설명 |
|---|---|---|---|
| settings | + notifications_on bool | true | 알림 전체 ON/OFF |
| settings | + dnd_start_minute, dnd_end_minute int? | null | 방해 금지 시간대(0~1439분) |
| settings | + reminders_seeded bool | false | 기본 반복 알림 생성 여부 |
| categories | + default_alarm text? | null | 카테고리 기본 일정 알림 JSON |
| reminders | type CHECK에 `event`, `morning` 추가 | | TableMigration으로 테이블 재작성(데이터 유지) |

reminders.rule JSON 형식은 06-m3 3.1절.

## 11. 스키마 v4 (2026-12-02, M7-3)
- `settings.theme_mode` TEXT NOT NULL DEFAULT `'system'`, CHECK IN (`system`, `light`, `dark`) — 다크 모드 화면 선택([설계 12](12-m7c-dark-mode.md)). v3 → v4는 addColumn만.
