# 하루칸 (time_tracker)

종이 타임트래커 다이어리를 그대로 옮기고 알림·타이머·위젯·통계를 덧붙인 시간 기록 앱입니다. 하루를 칸으로 나눠 계획한 시간과 실제로 보낸 시간을 함께 적고 돌아봅니다.

시간을 효율적으로 쓰라고 다그치지 않고, 내가 시간을 어떻게 쓰는지 알아차리도록 돕는 것이 목표입니다.

> Android용 개인 프로젝트입니다(현재 1.0.0). 스토어 정식 출시 계획은 없고, iOS는 폴더만 있으며 빌드와 동작을 확인하지 않았습니다.

| 오늘 | 주간 | 통계 |
|---|---|---|
| <img src="docs/store/images/screenshot-1-today.png" width="240" alt="오늘 보기: 시간대별 목표와 기록"> | <img src="docs/store/images/screenshot-2-weekly.png" width="240" alt="Weekly 타임테이블"> | <img src="docs/store/images/screenshot-5-stats.png" width="240" alt="통계 화면"> |

화면의 내용은 예시 데이터입니다.

## 주요 기능

| 구분 | 내용 |
|---|---|
| 월간 다이어리 | Focus board, Monthly focus, Calendar, Challenges, Monthly feedback |
| 주간 다이어리 | Weekly 타임테이블, Daily feedback, Time tracker, Weekly feedback |
| 목표와 기록 | 한 타임라인에 목표(점선)와 기록(실선)을 함께 적고, 목표는 ✓ 한 번으로 기록이 됩니다 |
| 통계 | 직접 만든 집중·낭비·일반 카테고리로 시간 달성률과 낭비율을 보고, 수치 목표 달성률은 따로 계산합니다 |
| 알림·타이머 | 피드백 작성과 계획 알림, 타이머로 바로 기록 |
| 홈 화면 위젯 | 오늘, 주간 타임테이블, 주간 요약, 월간 캘린더, 타이머, 챌린지 |
| 데이터 | 백업·복원, CSV 내보내기, 구글 드라이브로 기기 간 동기화(선택) |
| 그 밖에 | 다크 모드, 지문·PIN 앱 잠금 |

**서버가 없습니다.** 기록은 기기에 저장되고 인터넷 없이도 동작합니다. 동기화를 켜면 본인 구글 드라이브의 앱 전용 폴더에만 저장됩니다. 광고와 사용 분석 도구도 없습니다.

## 기술 스택

- **앱**: Flutter 3.47, Dart 3.13, Riverpod
- **저장**: Drift(SQLite)
- **위젯**: `home_widget` + Android 네이티브 위젯
- **동기화**: Google Sign-In, Google Drive API

## 시작하기

**필요한 것:** Flutter(Dart 3.13.7 이상), Android SDK, Android 기기나 에뮬레이터

```powershell
flutter pub get
flutter run
```

DB 테이블(`lib/data/db/tables.dart`)을 바꿨으면 코드를 다시 생성합니다.

```powershell
dart run build_runner build
```

### 검사와 빌드

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

release 빌드에는 업로드 키 정보가 든 `android/key.properties`가 필요하고, 없으면 빌드가 멈춥니다. 키 파일은 저장소에 없습니다. 만드는 방법은 [내부 테스트 배포 준비](docs/design/21-play-internal-test.md)에 있습니다.

### 구글 드라이브 동기화 (선택)

직접 빌드한 앱에서 동기화를 쓰려면 본인의 구글 클라우드 프로젝트에 OAuth 클라이언트를 만들고 웹 클라이언트 ID를 넘깁니다. 설정 방법은 [동기화 설계](docs/design/20-p2-sync.md)에 있습니다. 나머지 기능은 이 설정 없이 동작합니다.

```powershell
flutter run --dart-define=GOOGLE_WEB_CLIENT_ID=<웹 클라이언트 ID>
```

## 폴더 구조

| 위치 | 내용 |
|---|---|
| `lib/app/` | 앱 틀, 테마, 공통 위젯 |
| `lib/core/` | 날짜·블록·통계 계산 |
| `lib/data/` | DB와 저장소(repository) |
| `lib/features/` | 화면: 다이어리, 통계, 설정 등 |
| `lib/services/` | 동기화 등 기기·외부 연동 |
| `android/` | Android 설정과 홈 화면 위젯 |
| `test/` | 단위·DB·화면 테스트 |
| `docs/` | 기획, 설계, 검증 기준, 스토어 자료 |

## 문서

- [전체 문서 목록](docs/README.md)
- [제품 컨셉](docs/planning/03-product-concept.md)
- [기능 명세](docs/planning/04-feature-spec.md)
- [앱 구조](docs/design/01-architecture.md)
- [개인정보처리방침](docs/store/privacy-policy.md)

글꼴은 [Pretendard](https://github.com/orioncactus/pretendard)를 쓰며 [SIL Open Font License](assets/fonts/pretendard/OFL.txt)를 따릅니다.
