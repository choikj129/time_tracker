# 설계 20. P2 — 기기 간 동기화 (F-S05, Android 먼저)

> 근거: 결정 2026-12-02(구 Q-20) — [04-feature-spec.md](../planning/04-feature-spec.md) F-S05, [03-product-concept.md](../planning/03-product-concept.md) "로컬 우선", [08-tech-roadmap.md](../planning/08-tech-roadmap.md) 스택. 검증: REQ-SY-01~05, TC-SY-01~12. 작성 2026-12-02.

## 1. 범위
- **붙는 곳**: 설정 > 데이터 "기기 간 동기화"(보조 화면 — 다이어리 칸이 아니라 데이터 전체에 걸리는 기능이라 설정에 둔다).
- 저장소: 사용자 본인 구글 드라이브 **appDataFolder**(앱만 보이는 숨김 폴더, scope `drive.appdata`). 우리 서버 없음.
- 기기마다 **전체 상태 스냅샷** 파일 1개(`tt-<기기ID>.json.gz`)를 올리고, 다른 기기 파일을 받아 **행 단위로 합친다**(같은 행은 수정 시각이 늦은 쪽이 이김, 삭제는 표시로 전파).
- 시점: 앱 시작·복귀(**마지막 동기화 30초 이상 지났으면 매번** — 2026-12-03 실기기 피드백으로 5분 → 30초, 설계 22 2절)·백그라운드로 갈 때 + [지금 동기화]. 오프라인·로그아웃이면 조용히 건너뜀(앱은 그대로 동작).
- 안드로이드 먼저. 형식·엔진은 플랫폼 중립이라 iOS는 로그인 설정(iOS OAuth 클라이언트·URL scheme)만 더하면 된다.
- 앱이 꺼져 있을 때: 약 30분마다 주기 동기화 + 기록 체크인 알림 직전 동기화 (결정 2026-12-03, 구 Q-21 → [설계 23](23-background-sync.md)).
- 제외: 실시간 반영(푸시 — 서버 필요), 여러 계정, 동기화 끄면 드라이브 데이터 삭제(설정에 [드라이브 데이터 지우기]로 별도 제공).

## 2. 동기화하는 것 / 안 하는 것
| 대상 | 동기화 | 행 ID(uid) 규칙 |
|---|---|---|
| categories | ✅ | `cat:<처음 이름>` (두 기기의 기본 카테고리가 하나로 합쳐지게) |
| recurrences | ✅ | 랜덤 |
| time_blocks | ✅ | 반복으로 생긴 목표 `tb:r:<반복uid>:<start>`, 목표 확정으로 생긴 기록 `tb:p:<목표uid>:<start>`, 그 밖 랜덤 (두 기기가 같은 반복·자동 확정을 각자 만들어도 하나로) |
| months · weeks · week_plan_texts · time_tracker_reviews · daily_feedbacks · feedbacks | ✅ | 자연 키(`month:202612`, `week:…`, `wpt:<월>:<주>`, `ttr:…`, `dfb:<날짜>`, `fb:<scope>:<기간>`) |
| focus_board_items · monthly_goals · action_items · challenges · calendar_notes · todo_items | ✅ | 랜덤 |
| challenge_checks | ✅ | `cc:<챌린지uid>:<날짜>` |
| reminders | ✅ | 페이지 알림(대상 없음·custom 아님) `rem:<type>`, 그 밖 랜덤. `target_id`는 type별로 block→time_blocks, challenge→challenges, event→calendar_notes |
| settings | **다이어리 값만** | `settings` — 하루 시작·주 시작·기록 단위·자동 확정·속지·장시간 경고. 화면 모드·앱 잠금·알림 켜기·방해 금지·자동 확정 진행일은 기기별 |
| running_timer | ❌ 기기별 | — |

## 3. 구조
### 3.1 추적 표 (스키마 v6, Drift 테이블 정의·저장소 코드는 그대로)
- `sync_rows(tbl TEXT, uid TEXT, local_id INTEGER, updated_at INTEGER, deleted INTEGER, PRIMARY KEY(tbl, uid))` + 인덱스 `(tbl, local_id)`. `local_id` = 각 표의 `rowid`.
- `sync_meta(k TEXT PRIMARY KEY, v TEXT)`: `device_id`(UUID), `applying`(0/1), `last_sync_at`, `seen:<파일ID>`(받은 파일의 수정 시각), `account`(이메일, 표시용).
- **SQLite 트리거**(대상 표마다 INSERT/UPDATE/DELETE, `applying=0`일 때만)가 `sync_rows`를 유지한다 → 앱의 모든 저장 경로를 고치지 않아도 된다.
  - INSERT: 같은 `local_id`의 기존 uid가 있으면 재사용(insertOrReplace), 없으면 2절 규칙으로 uid → upsert, `updated_at = 지금(ms)`, `deleted = 0`.
  - UPDATE: `updated_at = 지금`(settings는 다이어리 값이 바뀐 경우만).
  - DELETE: `deleted = 1, updated_at = 지금`. FK CASCADE·SET NULL도 트리거가 돈다.
- 마이그레이션 v5→v6: 표 2개 + 트리거 생성 + 기존 행 전부 `sync_rows`로 채움(의존 순서대로 uid 계산).

### 3.2 스냅샷 (내보내기)
`{v:1, device, exportedAt, rows:[{t, u, at, d, c:{열:값}}]}` gzip JSON. `c`는 그 행의 열 전체에서 로컬 `id`를 빼고, FK 열은 **상대 uid**로 바꾼 값(없으면 null). 삭제 행은 `c` 없음. 1년 사용 시 수 MB(Q-20 추정).

### 3.3 합치기 (가져오기) — `applying=1`, 한 트랜잭션
1. 원격 행마다 로컬 `sync_rows`(tbl, uid)와 비교: 로컬 없음 또는 원격 `at` > 로컬 `at`이면 적용 대상.
2. 표 의존 순서(categories → recurrences → time_blocks → months … → reminders → settings)로:
   - 삭제: 로컬 행 `DELETE`, `sync_rows.deleted=1, updated_at=원격`.
   - 있음: FK uid → 로컬 id로 바꿔 `UPDATE … WHERE rowid=local_id`(없으면 `INSERT` 후 새 rowid 기록). 자기 참조(`plan_block_id`, `carried_from_id`)·`reminders.target_id`는 행을 다 넣은 뒤 두 번째로 채운다. 참조 대상이 없으면 null.
   - 자연 키 표에 같은 키의 로컬 행이 이미 있으면(uid가 같으므로) 그 행을 갱신.
3. 끝으로 CASCADE로 지워졌는데 표시가 없는 `sync_rows`를 `deleted=1`로 맞춘다.
4. Drift에 모든 표 변경을 알려(`notifyUpdates`) 화면·위젯·알림 재예약이 따라오게.
- 같은 시각 동점이면 로컬 유지. 시계가 틀린 기기는 그만큼 이기거나 진다(개인 사용이라 허용).

### 3.4 원격 (`SyncRemote`)
- `list()`·`download(id)`·`upload(name, bytes, existingId?)`. 구현: `DriveRemote`(googleapis `DriveApi`, `spaces: 'appDataFolder'`), 테스트용 `MemoryRemote`.
- 한 번의 동기화: 목록 → 내 것이 아닌 파일 중 수정 시각이 `seen`과 다른 것만 내려받아 합치기 → 내 스냅샷 올리기 → `last_sync_at`. 동시에 두 번 돌지 않게 잠금.

### 3.5 로그인 (`google_sign_in` 7)
- `GoogleSignIn.instance.initialize(serverClientId: <웹 클라이언트 ID>)` → [구글 계정 연결] 버튼에서 `authenticate()` → `authorizationClient.authorizeScopes([drive.appdata])` → `authClient` 로 Drive API.
- 이후엔 `attemptLightweightAuthentication()` + `authorizationForScopes()`로 조용히. 토큰이 없으면 자동 동기화는 건너뛰고 설정에 "다시 연결" 표시.
- 클라이언트 ID: `lib/services/sync/google_config.dart`의 상수(공개 값, 비밀 아님). 비어 있으면 설정에 "동기화 준비 안 됨(개발 설정 필요)".

### 3.6 화면 (설정 > 데이터)
- 연결 전: "기기 간 동기화 — 구글 드라이브의 앱 전용 폴더에 저장해요(다른 사람·앱은 못 봐요)" + [구글 계정 연결].
- 연결 후: 계정 이메일 · "마지막 동기화 12/2 14:05" · [지금 동기화] · [연결 끊기](드라이브 데이터는 남김, 구글 권한도 돌려줌 — 설계 25) · [드라이브 데이터 지우기](확인 창).
- 결과 토스트: "동기화했어요(받은 변경 n개)" / 실패 시 "동기화하지 못했어요: 인터넷 연결을 확인해 주세요".
- **연결 실패 창** (2026-12-02, 실기기에 USB 디버깅이 없어 원인을 볼 수 없던 문제): [구글 계정 연결]·첫 실행 [구글 계정으로 불러오기]에서 로그인이 예외로 끝나면 토스트 대신 창 "구글 계정을 연결하지 못했어요"(`sync-error`)에 **원인 안내 + 오류 코드**(구글 로그인 `GoogleSignInException`의 code·description, 그 밖은 예외 문자열 앞 200자, 길게 눌러 복사 가능)를 보여 준다. 안내: `canceled` → 직접 닫지 않았다면 앱 등록(SHA-1)·테스트 사용자 확인 / `clientConfigurationError` → 앱 등록(패키지·SHA-1·클라이언트 ID) 확인 / `providerConfigurationError` → 기기의 Google Play 서비스 확인 / `uiUnavailable`·`interrupted` → 다시 시도 / 그 밖 → 인터넷·계정 확인.
- 처음 연결하는 두 번째 기기: 합치기만 하면 되므로 별도 절차 없음(기본 카테고리는 이름 uid로 하나로 합쳐짐).

### 3.7 첫 실행 불러오기 (S-00 맨 앞, 사용자 지시 2026-12-02)
- 동기화가 준비된 빌드(`googleWebClientId` 있음)면 S-00 1단계 앞에 "이미 하루칸을 쓰고 있나요?" 화면: 설명 "구글 계정으로 연결하면 다른 기기에서 쓰던 카테고리·기록·설정을 그대로 가져와요" + [구글 계정으로 불러오기](채움) / [처음 시작하기](테두리). 준비 안 된 빌드는 바로 1단계.
- [불러오기] → 연결 + 동기화(처음 기기라 원격이 우선). 결과
  - 가져온 카테고리가 있으면: 알림 권한 요청(켜진 알림이 있을 때) → `onboarded = true`, `reminders_seeded = true`(기본 알림을 다시 심어 원격 알림과 두 벌 되지 않게) → 바로 오늘 보기. 토스트 "불러왔어요".
  - 원격에 데이터가 없으면(첫 기기): "불러올 기록이 없어요. 처음부터 설정해요" → 1단계. 연결은 유지되어 설정 완료 뒤 올라간다.
  - 실패·취소: 안내 토스트, 이 화면에 머문다.
- 1단계에서 [이전]으로 이 화면에 돌아올 수 있다.

## 4. 완료 기준
| ID | 기준 |
|---|---|
| C1 | analyze 0, 전체 테스트(스키마·의존성 변경), 디버그 빌드 |
| C2 | 트리거(추가·수정·삭제·replace·CASCADE·settings 부분), 마이그레이션 v5→v6 채움, 두 DB 사이 합치기(새 행·수정 LWW·삭제·FK·자기 참조·자연 키·반복/자동 확정 중복 없음·기본 카테고리 하나로·기기별 설정 유지), 스냅샷 왕복 — SY 카테고리 테스트(`MemoryRemote`로 두 DB) |
| C3 | 에뮬레이터: 구글 계정 연결 → [지금 동기화] → 드라이브 appData 파일 생성(사용자 OAuth 설정 후) |
| C4 | 실기기 2대(APK 설치, USB 없음): 체크리스트 — 한쪽 기록이 다른 쪽에 나타남, 양쪽 수정·삭제, 오프라인 후 재동기화 |

## 5. 사용자 준비 (한 번, 무료)
구글 클라우드 콘솔 → 프로젝트 만들기 → Drive API 사용 → OAuth 동의 화면(외부·테스트, 테스트 사용자에 본인 계정) → OAuth 클라이언트 2개: **Android**(패키지 `app.timetracker.time_tracker`, 디버그 서명 SHA-1) + **웹**(ID를 `serverClientId`로 씀). 웹 클라이언트 ID를 알려 주면 `google_config.dart`에 넣는다.
