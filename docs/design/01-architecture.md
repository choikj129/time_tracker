# 설계 01. 앱 아키텍처

> 근거: [08-tech-roadmap.md](../planning/08-tech-roadmap.md), [13-design-guide.md](../planning/13-design-guide.md). 작성 2026-11-30.

## 1. 스택
| 항목 | 선택 | 비고 |
|---|---|---|
| 프레임워크 | Flutter 3.47 / Dart 3.13 (stable) | 개발 PC Windows, Android 우선 |
| 상태 관리 | `flutter_riverpod` | Provider로 DB·리포지토리 주입, 테스트에서 override |
| 로컬 DB | `drift` + `drift_flutter` (SQLite) | 코드 생성: `drift_dev`, `build_runner` |
| 날짜 형식 | `intl` (ko_KR) | |
| 글꼴 | Pretendard (앱 번들, `assets/fonts/`) | 파일 미포함 시 시스템 글꼴로 대체 |
| 이후 마일스톤 | 알림 `flutter_local_notifications`(M3), 차트 `fl_chart`(M5), 위젯 `home_widget` + Android Glance(M6) | M0에서는 추가하지 않음 |

## 2. 프로젝트 위치
저장소 루트가 Flutter 프로젝트 루트다 (`pubspec.yaml`, `lib/`, `android/`, `ios/`, `test/`). 문서는 `docs/`, 에이전트 설정은 `.claude/`.
- 패키지명 `time_tracker`, Android applicationId `app.timetracker.time_tracker`.
- 플랫폼 폴더: `android`, `ios` (iOS는 생성만, 빌드·검증은 후순위).

## 3. 폴더 구조 (`lib/`)
```
lib/
 ├─ main.dart                 진입점: ProviderScope + App
 ├─ app/
 │   ├─ app.dart              MaterialApp, 테마, 홈 셸
 │   ├─ shell.dart            하단 메뉴(다이어리/통계/설정) 셸
 │   └─ theme/
 │       ├─ app_colors.dart   디자인 가이드 색 토큰
 │       ├─ app_text.dart     글자 크기·굵기 토큰
 │       ├─ app_shape.dart    모서리·그림자 (AppRadius, AppShadow)
 │       └─ app_theme.dart    ThemeData 조립
 ├─ core/
 │   └─ time/
 │       ├─ day_boundary.dart 논리적 날짜(하루 시작 04:00)
 │       └─ week_of_month.dart 주 시작·주차(목요일 규칙)
 ├─ data/
 │   ├─ db/
 │   │   ├─ tables.dart       Drift 테이블 정의 (설계 02)
 │   │   ├─ app_database.dart @DriftDatabase, 마이그레이션
 │   │   └─ app_database.g.dart (생성물)
 │   └─ providers.dart        DB Provider
 └─ features/
     ├─ diary/               다이어리 (오늘 보기·주간·월간 페이지) — M1~
     ├─ stats/               통계 — M5
     └─ settings/            설정 — M1~
```
M1에서 추가되는 폴더(core/blocks, data/repos, features 하위)는 [04-m1-weekly.md](04-m1-weekly.md) 4.1절.

규칙
- `core/`는 Flutter·DB에 의존하지 않는 순수 Dart (단위 테스트 용이).
- `data/`는 `core/`만 참조. `features/`는 `data/`·`core/`·`app/theme` 참조.
- 화면 하나 = `features/<영역>/<page>_page.dart`. 위젯 공통 요소는 `features/<영역>/widgets/`.

## 4. 시간 처리 원칙
- **저장은 UTC epoch 밀리초**(`int`). 표시할 때 기기 로컬 시간으로 변환.
- "어느 날의 기록인가"는 **논리적 날짜**로 계산: 로컬 시각이 하루 시작 시각(기본 04:00) 이전이면 전날. → `core/time/day_boundary.dart`
- 날짜만 필요한 값(일기·체크리스트 등)은 `yyyymmdd` 정수(`int dateKey`)로 저장 — 타임존과 무관하게 같은 날을 가리킴.
- 주차: 주 시작 요일(기본 일요일) 기준으로 주를 나누고, 그 주의 **목요일이 속한 달**이 소속 월, `주차 = ((목요일.day - 1) ~/ 7) + 1`. → `core/time/week_of_month.dart`
  - 주 시작을 월요일로 바꾸면 ISO 8601과 같아짐. 일요일 시작에서는 목요일이 주의 5번째 날이라 "더 많은 날이 속한 달"과 다를 수 있음(예: 1/28(일)~2/3(토) → 2월 1주차). 결정(Q-03)대로 목요일 기준을 따른다.

## 5. 테스트 전략
| 종류 | 대상 | 위치 |
|---|---|---|
| 단위 | `core/time/*` 경계 조건 | `test/core/` |
| DB | 메모리 DB로 테이블 생성·CRUD·제약 | `test/data/` |
| 위젯 | 앱 셸 렌더링, 하단 메뉴 | `test/app/` |
검증 명령: `flutter analyze`, `flutter test`, `flutter build apk --debug`.

## 6. 코드 규칙
- `flutter_lints` 기본 + `analysis_options.yaml`에서 생성 파일(`*.g.dart`) 제외.
- 화면에 보이는 문구는 한국어, 디자인 가이드 8절 문구 규칙.
- 색·글자 크기는 반드시 `app/theme` 토큰 사용(하드코딩 금지).
