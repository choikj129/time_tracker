# 설계 03. M0 — 프로젝트 셋업

> 로드맵: [08-tech-roadmap.md](../planning/08-tech-roadmap.md) 3절 M0. 아키텍처: [01-architecture.md](01-architecture.md), 스키마: [02-data-model.md](02-data-model.md). 작성 2026-11-30.

## 1. 목표
코드가 들어갈 뼈대를 만든다. 화면 기능은 M1부터. M0이 끝나면 앱이 빌드·실행되고, DB 스키마 전체와 시간 계산 핵심 함수가 테스트로 검증된 상태.

## 2. 범위
| # | 작업 | 산출물 |
|---|---|---|
| 1 | Flutter 프로젝트 생성 (루트, android·ios) | `pubspec.yaml`, `android/`, `ios/` |
| 2 | 의존성 추가 | flutter_riverpod, drift, drift_flutter, path_provider, intl / dev: drift_dev, build_runner, flutter_lints |
| 3 | 폴더 구조 | 01-architecture 3절 |
| 4 | 테마 토큰 | `app_colors.dart`, `app_text.dart`, `app_shape.dart`(AppRadius·AppShadow), `app_theme.dart` — 디자인 가이드 2~4절 값 |
| 5 | Drift 스키마 v1 | `tables.dart` 전 테이블 (02-data-model), `app_database.dart`, 첫 생성 시 settings 기본 행 |
| 6 | 시간 핵심 함수 | `logicalDateOf()`, `dateKeyOf()`, `weekStartOf()`, `weekOfMonth()` |
| 7 | 앱 셸 | 하단 메뉴 3개(다이어리/통계/설정) + 빈 페이지, 다이어리 첫 화면에 오늘의 논리적 날짜("12월 1일 화요일")와 주차 표시 |
| 8 | 테스트 | 시간 함수 단위 테스트, DB 스모크 테스트, 셸 위젯 테스트 |

Android 앱 이름(`android:label`)은 "타임트래커".

범위 밖: 실제 화면 기능, 알림, 위젯, 통계, Pretendard 글꼴 파일 포함(→ 7절).

## 3. 핵심 함수 명세 (`lib/core/time/`)
```dart
/// 시각 t의 논리적 날짜 (자정 기준 날짜, 시각 정보 없음). UTC로 들어오면 toLocal() 후 계산
DateTime logicalDateOf(DateTime local, {int dayStartHour = 4});
int dateKeyOf(DateTime date);            // 2026-12-01 → 20261201
DateTime dateFromKey(int key);

/// date가 속한 주의 시작일 (weekStart: DateTime.monday..sunday)
DateTime weekStartOf(DateTime date, {int weekStart = DateTime.sunday});

/// 주차: 그 주 목요일이 속한 달과 1~5
({int year, int month, int index}) weekOfMonth(DateTime date, {int weekStart = DateTime.sunday});
```
경계 테스트 케이스
| 입력 | 기대 |
|---|---|
| 2026-12-02 03:59 (dayStart 4) | 논리적 날짜 2026-12-01 |
| 2026-12-02 04:00 | 2026-12-02 |
| 2026-12-02 00:30, dayStart 0 | 2026-12-02 |
| 2026-12-03 (목), 주 시작 일 | 주 시작 2026-11-29 |
| 2026-11-29 ~ 12-05 주 | 2026년 12월 1주차 |
| 2026-12-27 ~ 2027-01-02 주 (목 12/31) | 2026년 12월 5주차 |
| 2027-01-31 ~ 02-06 주 (목 2/4) | 2027년 2월 1주차 |
| 2026-11-01(일) ~ 11-07 주 (목 11/5) | 2026년 11월 1주차 |
| 주 시작 월요일, 2026-12-31(목) | 주 시작 2026-12-28, 12월 5주차 |
| 연말 걸침: 2027-12-26(일) 주 (목 12/30) | 2027년 12월 5주차 |
| 2026-12-02 23:30, dayStart 23 | 12-02 / 22:59 → 12-01 |
| UTC 입력(로컬과 같은 시각) | 로컬 입력과 같은 결과 |
| 주 시작 수요일, 2026-12-01(화) | 주 시작 2026-11-25 |
| 주 시작 월요일, 2027-01-03(일) | 주 시작 2026-12-28, 2026년 12월 5주차 |

## 4. 완료 기준
| ID | 기준 | 확인 방법 |
|---|---|---|
| C1 | 정적 분석 경고·오류 0 | `flutter analyze` |
| C2 | 모든 테스트 통과 (시간 함수 3절 케이스 전부, DB 스모크, 셸 위젯) | `flutter test` |
| C3 | Android 디버그 빌드 성공 | `flutter build apk --debug` |
| C4 | 02-data-model의 모든 테이블이 스키마에 존재, settings 기본 행 생성 | DB 테스트에서 테이블 목록·기본 행 확인 |
| C5 | 테마 색 토큰이 디자인 가이드 값과 일치 | 코드 대조(리뷰) |
| C6 | 폴더 구조가 01-architecture 3절과 일치, `core/`는 Flutter·DB import 없음 | 코드 대조(리뷰) |

## 5. 검증 방식
메인 세션이 C1~C3 실행. 변경 범위가 넓어(스키마 전체·테마·셸) 작성자와 분리된 확인이 필요하므로 `verifier`(C1~C4)와 `code-reviewer`(C4~C6 + 버그)를 **병렬** 호출. 수정 필요 시 개발로 돌아가 최대 2회 반복.

## 6. 1차 검증 반영 (2026-11-30)
code-reviewer가 지적한 사항을 반영한다. 변경 내용은 [02-data-model.md](02-data-model.md) 7·8절에 있다.
- FK 삭제 정책, `plan_status` CHECK, 길이 SQL CHECK, 데이터 클래스 이름 변경.
- 시간 함수가 UTC 입력을 받으면 로컬로 바꾼다.
- 테마: `AppRadius`(card 16, sheet 22, sticker 14, pill 999, weeklyBlock 6, timelineBlock 10)와 `AppShadow`(card `0 1 2 .06`, floating `0 4 14 .12`, sheet `0 -8 24 .16`; 값은 확정 시안 v3.2 기준). sheetTitle에 고정폭 숫자.
- 추가 테스트(C2에 포함): settings·running_timer 한 행 강제, 범위 CHECK, plan_status CHECK, 길이 CHECK, 삭제 동작(SET NULL·CASCADE·거부), settings 기본값 전부, 3절에 추가한 경계 케이스.

## 7. Pretendard 글꼴 포함 (2026-12-01 사용자 승인)
- 출처: 공식 GitHub 배포본 `orioncactus/pretendard` v1.3.9 (`Pretendard-1.3.9.zip`), 라이선스 SIL OFL 1.1.
- 넣는 굵기: 400 Regular · 500 Medium(Material 기본 버튼·라벨) · 600 SemiBold · 700 Bold. 정적(static) 파일만 넣고, 가변 글꼴과 나머지 굵기는 넣지 않는다(용량 절약).
- 위치: `assets/fonts/pretendard/` + `OFL.txt`(라이선스 원문). `pubspec.yaml`의 `fonts:`에 family `Pretendard`로 굵기별 등록. 테마의 `fontFamily: 'Pretendard'`는 그대로.
- 라이선스 고지: 설정 화면의 오픈소스 라이선스(M6)에 표시할 수 있도록 `LicenseRegistry`에 OFL 원문을 등록한다.
- 완료 기준: C1~C3 유지 + C7 위젯 테스트에서 `FontLoader`로 Pretendard를 불러올 수 있고 pubspec의 굵기 4개 파일이 모두 존재.
