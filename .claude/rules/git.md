# 규칙: Git 커밋·푸시

원격: `https://github.com/choikj129/time_tracker.git` (브랜치 `main`). 등록 2026-12-03.

## 1. 커밋
- 작업 단위(기능·설계 문서 번호·버그 수정)별로 나눠 커밋한다. 메시지는 한국어, 첫 줄에 무엇을 했는지(설계 번호·기능 ID가 있으면 함께).
- 빌드 산출물(`build/`, `dist/`의 APK·AAB), 생성 파일(`.dart_tool/`, `.flutter-plugins-dependencies`, `ios/Flutter/ephemeral/`)은 커밋하지 않는다(`.gitignore`).

## 2. 푸시 전 보안·개인정보 점검 (필수, 사용자 지시 2026-12-03)
푸시할 때마다 **푸시할 커밋 전체**(`git diff origin/main..HEAD`, 첫 푸시는 `git ls-files` 전체)를 확인하고, 하나라도 걸리면 푸시하지 않고 고친 뒤(커밋에서 빼고 `.gitignore`에 추가, 이미 커밋됐으면 히스토리에서 제거) 사용자에게 보고한다.

| 점검 항목 | 예 |
|---|---|
| 서명 키·비밀번호 | `*.jks`, `*.keystore`, `android/key.properties`, `storePassword=`/`keyPassword=` 실제 값 |
| 비밀 키·토큰 | OAuth 클라이언트 **시크릿**(`client_secret*.json`, `GOCSPX-…`), API 키(`AIza…`), 액세스 토큰(`ghp_…`, `ya29.…`), 개인 키(`BEGIN PRIVATE KEY`), Play 업로드 서비스 계정 키(`play-publisher*.json`, `"type": "service_account"`·`private_key_id`가 든 JSON, 설계 26), `.env` |
| 개인정보 | 사용자 이메일·실명·전화번호·주소, 실제 기록이 든 DB(`*.sqlite`, `*.db`)·백업 파일·CSV 내보내기 |
| 로컬 환경 | `local.properties`, `.claude/settings.local.json`, 사용자 PC 경로가 박힌 생성 파일 |
| 큰 바이너리 | `dist/`의 APK·AAB, 에뮬레이터 스크린샷 원본 중 개인 데이터가 보이는 것 |

- 허용: OAuth **클라이언트 ID**(앱에 포함되는 공개 값), 인증서 SHA-1 지문, 문서 속 `…`로 가린 예시 값, 개인정보처리방침의 자리표시자(`[연락처 이메일]`).
- 점검 명령 예: `git ls-files | grep -iE "\.jks|\.keystore|key\.properties|local\.properties|\.sqlite|\.db$|\.env|client_secret|service-account|play-publisher|settings\.local"` 와 `git grep -nIiE "storePassword=[^…]|keyPassword=[^…]|GOCSPX|AIza[0-9A-Za-z_-]{20}|ghp_|ya29\.|BEGIN (RSA |)PRIVATE KEY|private_key_id|\"type\": \"service_account\"|@gmail\.com|@naver\.com"`.
- 보고에 "푸시 전 점검: 걸린 항목 없음" 또는 걸린 항목과 조치를 적는다.
