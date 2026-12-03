# 01. 시장 조사 — 타임트래커 앱 · 다이어리

> 목적: 유사 제품이 제공하는 기능을 전수 정리하여 **필수(Must) / 있으면 좋음(Nice)** 기능을 도출한다.
> 조사 기준일: 2026-11-30. 공개 스토어 페이지·리뷰 기사·제품 사이트 기반이며, 가격·기능은 수시로 바뀌므로 구현 직전 재확인 필요.

---

## 1. 조사 대상 분류

| 분류 | 대표 제품 | 핵심 성격 |
|---|---|---|
| A. 수동/타이머형 타임 트래커 | Toggl Track, Clockify, aTimeLogger, ATracker, Timely, EARLY(구 Timeular), TimeCamp, 데이 트래커 | "실제로 무엇에 썼는가" 기록 |
| B. 자동 추적형 | RescueTime, Memtime, Timing(mac), 스크린타임(iOS)/디지털 웰빙(Android) | 기기 사용 자동 기록 |
| C. 타임블로킹 플래너 | Structured, Tiimo, Sunsama, Akiflow, Google Calendar(Time Insights) | "무엇을 할 계획인가" 시각적 배치 |
| D. 집중/포모도로 | Forest, 열품타(열정품은타이머), Session, Be Focused, TickTick 포모도로 | 집중 세션 측정 |
| E. 습관/챌린지 | Habitica, Streaks, TickTick 습관, 마이루틴 | 반복 체크·연속 기록 |
| F. 저널/회고 | Daylio, Day One, 5 Minute Journal | 감정·감사·회고 |
| G. 종이 다이어리 | 프랭클린 플래너, 3P 바인더, 모트모트(10분 타임테이블), Full Focus Planner, Best Self Journal, Panda Planner, 참고 다이어리(사진) | 목표→주간→일간 루틴 + 피드백 |

---

## 2. 제품별 주요 기능

### A. 타임 트래커
| 제품 | 주요 기능 | 참고 포인트 |
|---|---|---|
| **Toggl Track** | 원탭 타이머, 수동 입력/수정, 프로젝트·태그, 유휴시간 감지, 오프라인 기록, 리포트, 캘린더 뷰 | 사후 수정·수동 입력이 핵심 요구사항 |
| **Clockify** | 타이머+타임시트, 캘린더 드래그 기록, 목표 시간, 대시보드 | 무료 범위 넓음, 업무 중심 |
| **aTimeLogger** | 무제한 활동 유형, 원탭 시작/정지, 동시 다중 활동, 파이차트/기간 통계, CSV 내보내기, 시작/정지 위젯, (유료) 포모도로·캘린더 연동·동기화 | **개인용 기록 UX의 기준점** |
| **ATracker** | 작업 버튼 그리드, 캘린더/리스트 뷰, 일·주·월 통계, 위젯 | 버튼형 빠른 기록 |
| **Timely** | 자동 기록 기반 타임시트, 위젯·단축어 | 자동화 |
| **EARLY** | 물리 큐브/앱으로 활동 전환, 자동 추적 | 전환 비용 최소화 |
| **데이 트래커**(국내, iOS) | 버튼 한 번 기록, 공부/일과/운동 분류, 순공시간 자동 계산 | 국내 "순공시간" 니즈 |

### B. 자동 추적
| 제품 | 주요 기능 | 참고 포인트 |
|---|---|---|
| **RescueTime** | 앱/웹 사용 자동 분류(생산적/산만), 집중 점수, 목표, 방해 차단 | **생산적 vs 낭비 분류 = 다이어리의 집중/낭비 개념과 동일** |
| **스크린타임/디지털웰빙** | 앱별 사용시간, 한도 | (Nice) 낭비 원인 분석의 "매개체" 자동 근거로 활용 가능 — OS 제약 큼 |

### C. 타임블로킹 플래너
| 제품 | 주요 기능 | 참고 포인트 |
|---|---|---|
| **Structured** | 색상 타임라인, 드래그 블록, 캘린더 연동(Apple/Google/Outlook), 반복 일정, 블록 시작 알림, 위젯, 인박스 | **계획 타임라인 UX 기준점** |
| **Tiimo** | 시각적 일과, 홈/잠금화면 위젯, Live Activities·Dynamic Island, 집중 타이머, Apple Watch | **위젯·라이브 액티비티 기준점** |
| **Sunsama** | 아침 계획 의식 → 저녁 회고 의식, 주간 목표, 작업별 예상/실제 시간 | **계획 vs 실제 비교 + 리추얼 흐름** |
| **Google Calendar Time Insights** | 캘린더 기반 시간 사용 통계 | 계획 데이터만으로 통계 |

### D. 집중/포모도로
| 제품 | 주요 기능 | 참고 포인트 |
|---|---|---|
| **Forest** | 집중 시 나무 성장, 이탈 시 실패, 태그 통계 | 게이미피케이션 |
| **열품타** | 과목별 스톱워치, 그룹 랭킹, 일/주/월 통계 | 국내 학습자 |
| **Session/Be Focused** | 포모도로, 세션 의도/회고 기록 | 세션 단위 회고 |

### E~F. 습관 · 저널
| 제품 | 참고 포인트 |
|---|---|
| Streaks / TickTick 습관 | 연속일(streak), 달력형 체크, 리마인더 → **30 days Challenge** 구현 참고 |
| Daylio | 기분·활동 태그 → 감정 통계 → **낭비 원인 "감정" 분석** 참고 |
| 5 Minute Journal | 감사/회고 템플릿 + 알림 → **Daily feedback** 참고 |

### G. 종이 다이어리
| 제품 | 참고 포인트 |
|---|---|
| 프랭클린 플래너 | 가치→목표→우선순위(ABC), 시간관리 매트릭스 |
| 3P 바인더 | 주간 타임테이블에 **계획·실행** 병기, 독서/성과 기록 |
| 모트모트 | **10분 단위 타임테이블** 칠하기 |
| Full Focus / Best Self | 분기·월 목표 → 주간 프리뷰 → 일간 Big 3 → 회고 |
| **참고 다이어리** | 월간(Focus board→SMART 목표→피드백) + 주간(타임테이블·집중/낭비·일일 피드백·Time tracker·주간 피드백) → [02-diary-analysis.md](02-diary-analysis.md) |

---

## 3. 기능 매트릭스 (시장 공통 → 요구 수준 판정)

| 기능 | 빈도 | 판정 | 비고 |
|---|---|---|---|
| 원탭 타이머 시작/정지 | 매우 높음 | **Must** | |
| 사후 수동 입력·수정 | 매우 높음 | **Must** | 기록을 잊었을 때 필수 |
| 타임라인(시간표) 블록 기록 | 높음 | **Must** | 다이어리 핵심 |
| 계획 vs 실제 병행 | 중간(Sunsama, 3P) | **Must** | 사용자 요구 |
| 활동 카테고리·색상 | 매우 높음 | **Must** | |
| 생산적/낭비 분류 | 중간(RescueTime) | **Must** | 다이어리의 집중/낭비 |
| 일/주/월 통계·차트 | 매우 높음 | **Must** | |
| 목표 시간 대비 달성률 | 높음 | **Must** | 다이어리 Time tracker |
| 반복 리마인더(작성 알림) | 높음 | **Must** | 사용자 요구 |
| 일정 시작 알림 | 높음 | **Must** | 사용자 요구 |
| 홈 화면 위젯 | 높음 | **Must**(주간/월간) | 사용자 요구 |
| 습관/챌린지 체크 | 높음 | **Must** | 다이어리 30 days Challenges |
| 회고 템플릿 | 중간 | **Must** | 다이어리 피드백 페이지 |
| 데이터 내보내기(CSV/백업) | 높음 | **Must** | 로컬 앱의 데이터 보존 |
| 인터랙티브 위젯(위젯에서 타이머) | 중간 | Nice | iOS 17+/Android |
| Live Activity / 상시 알림 타이머 | 중간 | Nice | 실행 중 타이머 표시 |
| 캘린더 연동(구글/애플) | 중간 | Nice | 계획 가져오기 |
| 포모도로 | 중간 | Nice | |
| 유휴/미기록 시간 감지 | 중간 | Nice | "기록 안 된 구멍" 알림 |
| 기기 간 동기화 | 높음 | Nice(후순위) | 개인용·미출시이므로 후순위 |
| 워치 앱 | 낮음 | Nice(후순위) | |
| 자동 추적(앱 사용) | 중간 | 제외 권장 | OS 제약, 개인 기록 철학과 상이 |
| 팀/청구서 | 높음(B2B) | 제외 | 개인용 |

---

## 4. 차별화 포인트 (이 앱이 기존 앱과 다른 점)

1. **목표 → 시간 → 회고의 폐쇄 루프**: 대부분의 앱은 "기록"이나 "계획" 중 하나에 강하다. 이 앱은 월간 SMART 목표 → 주간 계획 → 일간 계획/실제 → 주간/월간 피드백까지 한 흐름으로 연결한다.
2. **낭비 시간 원인 분석**: 낭비 시간을 환경/시간대/사람/매개체/감정으로 구조화해 기록하고 해결 방안까지 적는 기능은 시장에 거의 없다.
3. **종이 다이어리의 리추얼 보존**: 작성 단계(Step 1~6)를 가이드형 위저드로 재현.

---

## 출처
- [TechRadar — Best time management app of 2026](https://techradar.com/best/best-time-management-solution)
- [Zapier — Best time tracking apps](https://zapier.com/blog/best-time-tracking-apps/)
- [Toggl — Best time tracker apps for iPhone](https://toggl.com/blog/best-time-tracker-apps-iphone)
- [Habi — Best daily planner apps 2026](https://habi.app/insights/best-daily-planner-apps/)
- [myhours — Feature comparison matrix](https://myhours.com/feature-comparison-matrix-10-popular-time-trackers)
- [App Store — aTimeLogger](https://apps.apple.com/py/app/atimelogger-personal-tracker/id1087340819?l=en-GB)
- [Tiimo — Widgets & Live Activities](https://www.tiimoapp.com/product/widgets-live-activities)
- [Carly — Tiimo vs Structured](https://www.usecarly.com/blog/tiimo-vs-structured/)
- [App Store — 데이 트래커](https://apps.apple.com/kr/app/%EB%8D%B0%EC%9D%B4-%ED%8A%B8%EB%9E%98%EC%BB%A4-%EC%8B%9C%EA%B0%84%EA%B8%B0%EB%A1%9D-%ED%95%98%EB%A3%A8-%EC%9D%BC%EA%B3%BC-%EA%B3%B5%EB%B6%80%EC%8B%9C%EA%B0%84/id6755346512)
- [TimeCamp — Best time recording apps 2026](https://timecamp.com/best-time-recording-apps)
