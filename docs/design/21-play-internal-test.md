# 설계 21. 플레이 스토어 내부 테스트 배포 준비

> 근거: 사용자 지시 2026-12-02("내부테스트 버전 만들기"). 출시 계획은 그대로 없음 — 본인 기기 설치 경로를 사이드로드 APK에서 플레이 스토어 **내부 테스트**로 바꾸는 것. 작성 2026-12-02.

## 1. 범위
- 정식 서명: 업로드 키(사용자가 만든 `keystore`)로 release 빌드 서명. 키·비밀번호는 저장소 밖.
- 배포 파일: AAB(`flutter build appbundle`). 버전 `1.0.0+1`부터, 올릴 때마다 `+N` 증가.
- 스토어 자료(`docs/store/`): 문안(이름·짧은 설명·자세한 설명), 개인정보처리방침, 데이터 보안 답안, 앱 콘텐츠 설문 답안, 스크린샷, 대표 이미지(1024×500), 아이콘 512.
- 제외: 정식 출시(프로덕션), 비공개·공개 테스트, iOS.

## 2. 서명 설정
- `android/key.properties`(git 제외 — `android/.gitignore`에 이미 있음):
  ```
  storeFile=D:/key/harukan-upload.jks
  storePassword=…
  keyAlias=upload
  keyPassword=…
  ```
- `android/app/build.gradle.kts`: `key.properties`가 있으면 `release` 서명 구성을 만들어 release 빌드에 쓴다. ~~없으면 디버그 키~~ → **없으면 release 패키징(APK·AAB)이 실패한다**(결정 2026-12-03, 구 Q-26, 설계 25 — 실수로 디버그 서명 AAB를 만들지 않게). 난독화(R8 minify)는 쓰지 않는다(오픈 저장소·플러그인 호환).
- Play 앱 서명 사용: 구글이 앱 서명 키를 보관하고, 우리는 업로드 키로만 서명해 올린다.

## 3. 구글 로그인 (설계 20 3.5절 보완)
- 플레이 스토어로 받은 앱은 **앱 서명 키**로 서명되므로 그 SHA-1로 Android OAuth 클라이언트를 하나 더 만든다(Play Console > 테스트 및 출시 > 앱 무결성 > 앱 서명). 업로드 키로 서명한 APK를 직접 깔아 볼 때는 업로드 키 SHA-1 클라이언트도 필요.
- **확정 값 (2026-12-03)**: Play 앱 서명 키 SHA-1 `84:5C:14:E4:33:BD:17:DF:E0:85:B5:3E:4B:4A:E8:1A:AC:0F:30:47` → 구글 클라우드 Android 클라이언트 "하루칸 - 앱". 키 업그레이드를 요청하지 않는 한 업데이트·새 빌드에도 바뀌지 않는다. (업로드 키 `BB:CE:…:F9:2A`, 디버그 키 `4B:8A:…:B4:91`, 플레이 소스 스탬프 `B1:AF:…:86:D6`는 스토어 설치본 로그인과 무관)
- 값이 틀리면 로그인이 `canceled: [16] Account reauth failed`로 실패한다(계정을 고른 직후). 확인법: Play Console 앱 번들 탐색기 > 서명된 범용 APK 다운로드 → `apksigner verify --print-certs`의 Signer #1 SHA-1.
- 드라이브 앱 전용 폴더는 클라우드 프로젝트 단위라 기존 동기화 데이터를 그대로 불러올 수 있다.

## 4. 기존 설치에서 옮기기
서명이 달라 덮어 설치 불가 → [지금 동기화] + 백업 파일 저장 → 삭제 → 스토어 설치 → 첫 화면 [구글 계정으로 불러오기](설계 20 3.7절).

## 4-1. 개인정보처리방침 점검 반영 (2026-12-02)
처리방침을 앱 동작·Google Play 사용자 데이터 정책·개인정보 보호법 제30조와 대조한 결과.

**정책 요구 → 반영**
- Play: 처리방침을 **앱 안에서도** 볼 수 있어야 한다(링크 또는 본문). → 설정 > 앱 정보 > **개인정보처리방침** 화면에 본문을 넣는다(`lib/features/settings/privacy_page.dart`, 인터넷 없이 보임). 웹 페이지(`docs/store/privacy-policy.html`)와 같은 내용을 유지한다 — 바꿀 때 둘 다.
- Play: 개발자 정보·문의처, 보유·삭제 방침. 보호법 제30조: 처리 목적·항목·보유 기간·파기·제3자 제공·위탁·국외 이전·정보주체 권리·안전성 조치·보호책임자·자동 수집 장치·변경. → 개발자가 받는 정보가 없어도 각 항목을 "없음/해당 없음"으로 명시.
- Google API 사용자 데이터 정책: 제한적 사용(Limited Use) 준수 문구.

**앱 동작과 어긋난 것 → 수정**
- **안드로이드 자동 백업**이 켜져 있었다(`allowBackup` 기본값 true). 앱 DB가 새 폰 복원·기기 간 이전으로 복사되면 `sync_meta.device_id`까지 복사돼 두 폰이 같은 동기화 파일(`tt-<기기ID>`)을 덮어쓰고 서로의 변경을 못 받는다(설계 20 3.4절 "내 것이 아닌 파일"). 버그로 보고 **자동 백업·기기 간 이전에서 앱 데이터를 모두 뺀다**: `android:allowBackup="false"`, `android:fullBackupContent="false"`, `android:dataExtractionRules="@xml/data_extraction_rules"`(cloud-backup·device-transfer 모두 exclude). 새 폰으로 옮길 때는 동기화 또는 백업 파일(설계 20 3.7절, F-S02)을 쓴다.
- 같은 이유로 **백업 파일 복원**도 다른 폰에서 하면 기기 ID가 겹친다. → 복원(`replaceDatabase`)할 때 교체할 사본의 `sync_meta`에서 `device_id`를 새 무작위 값으로 바꾸고 `seen:*`·`last_sync_at`을 지운다(연결 계정 `account`는 유지). 같은 폰에서 복원해도 예전 ID의 드라이브 파일은 "다른 기기" 파일로 한 번 합쳐질 뿐 문제없다. v6 이전 백업은 `sync_meta`가 없으므로 건너뛰고, 열 때 마이그레이션이 새 ID를 만든다.
- 처리방침에 빠졌던 것: 동기화 파일의 **임의 기기 구분 번호**, 백업 파일에 연결 계정 이메일이 포함됨, 홈 화면 위젯·알림에 기록 내용이 보임, 구글 계정 접근 권한 철회 방법, 진동·네트워크 상태 권한.
- 데이터 보안 "데이터 삭제 요청 가능 = 예"에 필요한 **데이터 삭제 URL** 페이지 `docs/store/data-deletion.html`(기기·드라이브·백업 파일 삭제 단계, 처리방침 3·6절과 같은 내용).
- 데이터 보안 답안에 "기기 또는 기타 ID"(동기화, 선택) 추가 → [listing.md 4절](../store/listing.md).

**완료 기준 추가**
| ID | 기준 |
|---|---|
| C5 | 설정 > 앱 정보 > 개인정보처리방침이 열리고 본문 항목(1~12)이 보인다 — TC-ST-10 |
| C6 | 릴리스 병합 매니페스트에 `allowBackup=false`·`dataExtractionRules` 적용 |
| C7 | 복원하면 기기 ID가 바뀌고 `seen:*`·`last_sync_at`이 비며 계정·기록은 그대로 — TC-BK-05 |

## 5. 완료 기준
| ID | 기준 |
|---|---|
| C1 | analyze 0, 전체 테스트(Android 빌드 설정 변경), `key.properties` 없을 때 release APK 빌드 성공(디버그 키) |
| C2 | `key.properties` 있을 때 AAB 빌드 성공, 업로드 키로 서명됨(`keytool -printcert -jarfile`) |
| C3 | `docs/store/` 자료가 Play Console 요구 규격(글자 수·이미지 크기)에 맞음 |
| C4 | (사용자) 내부 테스트 트랙에 올려 폰에서 설치·구글 로그인·불러오기 — D |
