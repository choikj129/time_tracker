# 설계 26. Play Console 내부 테스트 업로드 스크립트

> **도구 위치 변경(2026-12-09): 스크립트는 전역 스킬 `~/.claude/skills/play-upload/`로 옮기고 앱별 설정 `play-upload.json`을 읽게 바꿨다 → [설계 27](27-play-upload-shared.md).** 아래의 `tool/play_upload.py` 경로는 옮기기 전 기준이다.
>
> 근거: 사용자 지시 2026-12-09("여기서 .aab 파일 완성하면 play console에 api로 배포", "설계부터 진행"). 설계 21의 배포 범위(**내부 테스트만**, 프로덕션·비공개·공개 테스트 제외)는 그대로이고, 손으로 하던 업로드를 스크립트로 바꾼다. 앱 코드는 바뀌지 않는다. 검증: REQ-RL-01~05, TC-RL-01~08. 작성 2026-12-09.

## 1. 범위
| 포함 | 제외 |
|---|---|
| `tool/play_upload.py`: AAB 1개를 internal 트랙에 올리고 출시명·ko-KR 출시 노트를 붙인다 | 프로덕션·비공개·공개 테스트 트랙 (스크립트가 거부) |
| 올리기 전 점검(버전·서명·노트 길이)과 미리 보기(`--dry-run`, 기본) | 스토어 등록정보·스크린샷·데이터 보안 답안 수정 |
| 실패하면 편집(edit)을 버려 Console에 반쯤 바뀐 상태가 남지 않게 | 빌드(`flutter build appbundle`)는 지금처럼 따로 |
| 자동 테스트 `tool/test_play_upload.py` (네트워크 없이) | MCP 서버·Gradle 플러그인 (2절) |

## 2. 방식 선택
- **Google Play Developer API v3를 REST로 직접 호출하는 작은 Python 스크립트**. 개발 PC에 Python 3.11이 있고 `tool/gen_privacy.py`와 같은 자리다.
- 고르지 않은 것:
  - Gradle Play Publisher 플러그인: 공통 파일(Android 빌드 설정)을 바꿔 전체 검증이 필요하다. 또 빌드할 때마다 출시 권한 키를 Gradle이 읽게 된다.
  - 제3자 MCP 서버: 공식 제품이 아니고, 출시 권한 키를 외부 코드에 맡겨야 한다.
- 의존성: `google-auth`(서비스 계정 토큰 발급)와 `requests`. 저장소가 아니라 사용자 PC의 Python에 설치하고, 목록은 `tool/requirements-play.txt`에 둔다. `google-api-python-client`는 쓰지 않는다(필요한 엔드포인트가 6개뿐이다).

## 3. 사용자가 한 번 하는 설정
Claude는 계정을 만들거나 키를 받지 않는다. 아래는 사용자가 직접 한다.
1. Google Cloud Console(기존 하루칸 프로젝트 또는 새 프로젝트)에서 **Google Play Android Developer API**를 사용 설정한다.
2. 같은 프로젝트에서 서비스 계정을 만든다. Cloud 쪽 역할은 주지 않는다. 키 → JSON 키를 만들어 `D:\key\play-publisher.json`에 둔다(저장소 밖, 설계 21의 업로드 키와 같은 폴더).
3. Play Console → 사용자 및 권한 → 새 사용자 초대 → 서비스 계정 이메일 → 앱 권한에서 **하루칸만** 고르고, 테스트 트랙 출시 권한만 준다. 계정 전체 권한·프로덕션 출시·재무 권한은 주지 않는다. 화면의 정확한 권한 이름은 설정할 때 확인한다.
4. PC에서 한 번: `python -m pip install -r tool/requirements-play.txt`

거두는 방법: Play Console에서 그 사용자를 지우거나 Cloud에서 키를 삭제한다. 키가 새면 Cloud에서 바로 키를 삭제한다.

## 4. 스크립트 동작
```
python tool/play_upload.py                 # 미리 보기만 (네트워크 없음)
python tool/play_upload.py --upload        # 올리기 (Play에 draft 출시 생성)
python tool/play_upload.py --upload --rollout   # 올리고 내부 테스터에게 바로 배포
```
옵션:
- `--aab <경로>`: 기본은 `dist/harukan-<pubspec 버전>.aab`.
- `--key <경로>`: 기본은 환경 변수 `HARUKAN_PLAY_KEY`, 없으면 `D:/key/play-publisher.json`.

### 4.1 입력 (모두 저장소 안에서 읽음)
| 값 | 출처 |
|---|---|
| 패키지 이름 | 상수 `app.timetracker.time_tracker` |
| 버전 이름·코드 | `pubspec.yaml`의 `version: 1.0.0+N` |
| 출시명·출시 노트 | `docs/store/listing.md` 7절에서 제목이 `### <이름> (<코드>)`인 항목의 `출시명` 줄과 ` ```<ko-KR>…</ko-KR>``` ` 블록 |
| AAB | `--aab` 또는 기본 경로 |

### 4.2 올리기 전 점검 (하나라도 걸리면 네트워크 없이 멈춤, 종료 코드 2)
1. 트랙은 `internal`로 고정한다. 트랙을 고르는 옵션은 없다.
2. AAB 파일이 있고, `META-INF/UPLOAD.RSA`와 `UPLOAD.SF`가 들어 있다(업로드 키 서명, 설계 21 C2). 디버그 서명은 거부한다.
3. AAB 파일 이름에 든 버전(`harukan-<이름>+<코드>.aab`)이 `pubspec.yaml`과 같다. 기본 경로가 아닌 다른 이름이면 이 점검은 건너뛴다.
4. `listing.md` 7절에 그 버전 코드의 항목이 있다. 출시명이 50자 이하이고, 출시 노트가 1~500자이다(Play 제한).
5. 키 파일이 있다. 미리 보기에서는 있는지만 보고, 열지 않는다.

미리 보기는 패키지, 버전, 트랙, 출시 상태, 출시명, 노트 글자 수와 본문, AAB 크기와 SHA-256을 출력한다.

### 4.3 올리기 (`--upload`)
1. 키로 `https://www.googleapis.com/auth/androidpublisher` 범위 토큰만 받는다.
2. `edits.insert`로 편집을 만든다.
3. `edits.tracks.get(internal)`로 지금 트랙의 버전 코드들을 읽는다. 새 코드가 그보다 크지 않으면 멈춘다. 73MB를 올리기 전에 거른다.
4. `edits.bundles.upload`로 AAB를 올린다. `uploadType=media`이고 시간 제한은 5분이다.
5. `edits.tracks.update(internal)`로 출시 1개를 넣는다: `name`=출시명, `versionCodes`=[N], `releaseNotes`=[{ko-KR}], `status`=`draft`(기본) 또는 `completed`(`--rollout`). 본문에는 새 출시만 보낸다. 공식 문서의 draft·출시 예시가 이 형태다 [https://developers.google.com/android-publisher/tracks]. 지금 배포 중인 출시는 draft를 배포할 때까지 그대로 서비스된다고 본다 [추정 — TC-RL-08에서 확인].
6. `edits.commit`
7. 3~6단계 중 실패하면 `edits.delete`로 편집을 버리고 종료 코드 1로 끝낸다. 오류는 HTTP 상태와 Google 응답의 `error.message`만 출력한다.

- 모든 요청은 HTTPS이다. 기본 주소 `androidpublisher.googleapis.com`은 상수로 둔다.
- 결과로 버전 코드와 Console의 내부 테스트 화면 안내를 출력한다.

### 4.4 Claude가 실행할 때
- 배포는 외부로 내보내는 작업이므로 매번 미리 보기를 먼저 돌린다. 버전, 상태, 출시 노트를 사용자에게 보여 주고 "올려" 같은 확인을 받은 뒤 `--upload`를 실행한다. 이전 확인은 다음 업로드로 이어지지 않는다.
- `--rollout`은 사용자가 그 업로드에서 바로 배포하라고 말했을 때만 쓴다.
- 업로드에 성공하면 `listing.md` 7절의 그 버전 제목 옆에 `— Play 업로드 YYYY-MM-DD (draft|배포)`를 적어 커밋한다.

## 5. 보안
| 항목 | 처리 |
|---|---|
| 키 보관 | 저장소 밖(`D:\key\`). 스크립트는 경로만 받고 내용·서비스 계정 이메일·토큰을 출력하지 않는다. Claude도 키 파일을 열거나 읽지 않는다 |
| 커밋 방지 | `.gitignore`에 `*service*account*.json`, `sa-key*.json`, `play-publisher*.json` 추가(구글 기본 이름 `<프로젝트>-<해시>.json`은 이름으로 못 잡으므로 아래 내용 grep이 두 번째 방어선). git.md 푸시 전 점검 grep에 `"type": "service_account"`·`private_key_id` 추가 |
| 권한 최소 | API 범위는 `androidpublisher` 하나. Play 쪽은 하루칸 앱의 테스트 트랙 출시만(3절) |
| 잘못된 대상 | 트랙은 internal로 고정, 패키지 이름은 상수. 프로덕션으로 가는 길이 코드에 없다 |
| 로그 | 요청 URL의 편집 ID, HTTP 상태, 오류 메시지만 출력한다. 요청 헤더(토큰)는 출력하지 않는다 |
| 개인정보 | 올리는 것은 AAB와 이미 공개될 출시 노트뿐이다. 개인정보처리방침에는 변경이 없다(앱 동작이 그대로라서) |

## 6. 문서 갱신
- `docs/README.md` 인덱스에 설계 26을 추가한다.
- `01-requirements.md`에 카테고리 `RL`(배포 도구)과 REQ-RL-01~05를, `02-functional-spec.md`에 1.3 대응표 행과 TC-RL-01~08을 추가한다.
- `.claude/rules/git.md` 2절 점검표와 grep 예시에 서비스 계정 키를 추가한다.
- `docs/store/listing.md` 7절 머리말에 "업로드는 `tool/play_upload.py`(설계 26)"를 적는다.

## 7. 완료 기준
| ID | 기준 |
|---|---|
| C1 | `python -m unittest tool/test_play_upload.py` 통과 — TC-RL-01~07 (네트워크 없이, HTTP는 가짜 세션) |
| C2 | 미리 보기를 `dist/harukan-1.0.0+4.aab`로 실행하면 점검을 통과하고 요약이 나온다. 키 없이도 미리 보기는 동작하고, `--upload`만 키 없음으로 멈춘다 |
| C3 | 변경분 보안 검토(`code-reviewer` 병렬): 키·토큰이 출력·파일에 남지 않는가, internal 밖으로 갈 길이 없는가, 실패 때 편집이 버려지는가 |
| C4 | (사용자 설정 후, D) 다음 업로드에서 internal 트랙에 draft 출시가 생기고 출시명·노트가 맞다 — TC-RL-08 |
