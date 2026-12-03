# 설계 23. 앱이 꺼져 있을 때 동기화 — 체크인 알림 직전 동기화 + 주기 동기화

> 근거: 실기기 피드백 2026-12-03 — 폰 A에 15:00 "13:00–15:00 기록이 비어 있어요"(F-N10 기록 체크인)가 왔는데 폰 B에는 13–14 기록이 있었다. 원인: 체크인 알림은 미리 예약되고, A는 앱을 열 때만 다른 기기 기록을 받는다(설계 20 1절). 결정 2026-12-03(구 Q-21): **(가) 알림 직전 동기화 + (나) 주기 동기화 둘 다**. 기능: F-S05(P2)·F-N10(P1). 검증: REQ-SY-07~08, TC-SY-17~20. 작성 2026-12-03.

## 1. 범위
- 포함: 백그라운드용 구글 인증, 백그라운드 동기화 한 번(받기·올리기·재예약·위젯 갱신), 체크인 알림 2분 전 정확한 알람, 30분 주기 작업. 안드로이드만.
- 제외: 실시간 전달(푸시, 서버 필요), iOS 백그라운드 작업, 동기화 주기 설정 화면(고정 30분).
- 붙는 곳: 설정 > 데이터 > 기기 간 동기화(연결하면 켜지고 끊으면 꺼짐, 따로 켜는 스위치 없음) + ④ Weekly 🔔 기록 체크인(알림 판정).

## 2. 백그라운드 인증
- 지금의 조용한 인증(`attemptLightweightAuthentication`)은 화면(Activity)이 있어야 해서 백그라운드에서 실패한다.
- `SyncAuth.backgroundClient(email)`: 저장한 연결 계정 이메일(`sync_meta.account`)로 드라이브 앱 폴더 권한 토큰을 **묻지 않고** 요청한다(`GoogleSignInPlatform.clientAuthorizationTokensForScopes`, `promptIfUnauthorized: false`). 이미 허용된 권한이면 화면 없이 토큰이 나오고, 사용자 확인이 필요하면 null → 이번 백그라운드 동기화는 건너뛴다.
- 테스트는 `FakeSyncAuth.backgroundClient`(연결된 상태면 클라이언트, `backgroundFails`면 null).

## 3. 백그라운드 동기화 한 번 (`backgroundSyncOnce`)
별도 isolate(알람·주기 작업)에서 DB를 열고 실행한다. 순서:
1. 연결 계정이 없으면 동기화하지 않는다.
2. 마지막 동기화가 30초 안(`autoSyncEvery`)이면 받지 않는다(앱이 방금 동기화함).
3. 그 밖에는 `backgroundClient` → `syncOnce`(설계 20 3.4절, 받고 올리기). 실패(오프라인·인증)는 조용히 끝.
4. **항상** 알림을 다시 예약한다(`rescheduleAll`) — 받은 기록으로 체크인이 빠지고, 다음 직전 알람도 다시 건다.
5. 받은 것이 있으면 위젯 갱신(데이터 위젯 + 그림 위젯 시도, 그림이 배경에서 실패하면 다음 앱 실행 때), 앱이 떠 있으면 포트로 화면 갱신(`dbChangedPortName`).

## 4. (가) 체크인 알림 직전 동기화
- 체크인 알림 예약은 **그대로 둔다**(대비책). 동기화가 실패하거나 절전으로 네트워크가 막혀도 지금처럼 알림이 간다.
- 재예약(`rescheduleAll`) 때 동기화가 연결돼 있으면, 앞으로 예약된 체크인 중 **가장 이른 것의 2분 전**(`preSyncLead`)에 정확한 알람 하나를 건다(`android_alarm_manager_plus`, 고정 id `preSyncAlarmId`, 같은 id로 다시 걸면 바뀜). 체크인이 없거나 연결 안 됐으면 알람을 취소한다.
  - 2분 전이 이미 지난 체크인은 건너뛰고 그다음 것(알람이 바로 울리며 되풀이되지 않게).
  - 판정: `nextPreSyncAt(plan, now)` — 체크인 id 범위(`isCheckinId`)만, `when − 2분 > now`.
- 알람이 울리면 3절 실행 → 재예약에서 그 구간에 받은 기록이 있으면 그 체크인 알림이 빠지고, 다음 체크인 기준으로 알람이 다시 걸린다.
- 정확한 알람 권한(알림에서 이미 요청)이 없으면 대략 시각(`allowWhileIdle`)으로. 알람 플러그인은 권한이 없을 때 예외 없이 알람을 건너뛰므로 **먼저 권한을 확인**해 정확/대략을 고른다(에뮬레이터 검증 2026-12-03에서 발견).
- 한계: B가 마지막 2분 안에 입력한 기록, 절전(Doze)으로 네트워크가 막힌 경우는 지금과 같다.

## 5. (나) 주기 동기화
- `workmanager` 주기 작업 `harukan-sync`: **30분마다**(배터리 고려, 안드로이드 최소 15분), 네트워크 연결 조건, 이미 있으면 유지(`keep`).
- 등록: 구글 계정 연결 성공 시, 앱 시작 때 연결돼 있으면(앱 업데이트·재부팅 뒤에도 유지되도록). 취소: [연결 끊기].
- 실행: 3절. 재부팅 뒤 직전 알람은 사라지지만 다음 주기 작업(또는 앱 실행)의 재예약에서 다시 걸린다.
- 시각은 정확하지 않고 절전 중에는 밀릴 수 있다(안드로이드 제약).

## 6. 구조
| 파일 | 내용 |
|---|---|
| `lib/services/sync/background_sync.dart` | `BackgroundSyncPort`(직전 알람·주기 작업 켜고 끄기) + `FakeBackgroundSync` + `AndroidBackgroundSync`, `backgroundSyncProvider`, `backgroundSyncOnce`, 진입점 `preSyncAlarmCallback`·`workmanagerDispatcher`(`@pragma('vm:entry-point')`) |
| `lib/core/notify/plan.dart` | `isCheckinId`, `preSyncLead`(2분), `nextPreSyncAt` |
| `lib/services/scheduler.dart` | `rescheduleAll(…, {preSync})` — 연결돼 있으면 직전 알람 맞추기 |
| `lib/services/sync/google_auth.dart` | `SyncAuth.backgroundClient(email)` |
| `lib/services/sync/sync_service.dart` | 연결 → 주기 켬, 끊기 → 주기·직전 알람 끔, 시작 때 연결돼 있으면 주기 켬 |
| `lib/main.dart` | `AndroidAlarmManager.initialize()`, `Workmanager().initialize(workmanagerDispatcher)`, 실제 포트로 교체 |
| `AndroidManifest.xml` | `WAKE_LOCK` 권한, 알람 플러그인 서비스·수신기 |
| (자동 병합) | `workmanager`가 `FOREGROUND_SERVICE`·`FOREGROUND_SERVICE_SHORT_SERVICE`를 추가한다. `shortService`는 Play Console 포그라운드 서비스 신고 대상이 아니라 추가 신고 없음(`dataSync`는 쓰지 않음) |
- 다른 배경 처리(알림 버튼·위젯 버튼)의 재예약도 실제 포트를 넘겨 직전 알람이 같이 맞춰지게 한다.

## 7. 개인정보처리방침
- 1절 동기화 항목·4절 "시기와 방법"에 "앱이 꺼져 있을 때도 약 30분마다, 기록 체크인 알림 직전" 추가, 9절 권한에 "백그라운드 작업(화면 깨우기 포함): 동기화". 시행일 2026-12-03. 앱 본문·웹 공개본은 `tool/gen_privacy.py`로 다시 만든다.

## 8. 완료 기준
| ID | 기준 |
|---|---|
| C1 | analyze 0, 전체 테스트(의존성·매니페스트 변경), 디버그 APK·AAB 빌드 |
| C2 | 직전 알람 시각: 가장 이른 체크인 2분 전, 2분 안에 닥친 것은 건너뜀, 체크인 아닌 알림 무시, 없으면 취소 — TC-SY-17 |
| C3 | 재예약: 연결됐으면 직전 알람을 걸고, 연결 안 됐으면 취소 — TC-SY-18 |
| C4 | 백그라운드 동기화: 다른 기기 기록을 받아 그 구간 체크인이 빠짐 / 미연결은 원격을 안 건드림 / 인증 실패면 체크인 그대로(대비책) / 30초 안이면 받지 않음 — TC-SY-19 |
| C5 | 주기 작업: 연결하면 켜짐, 끊으면 꺼짐(직전 알람도), 시작 때 연결돼 있으면 켜짐 — TC-SY-20 |
| C6 | 에뮬레이터: 새 플러그인 포함 앱이 정상 실행(오늘 보기), 미연결 상태에서 배경 작업 없음 — E |
| C7 | 실기기: B에서 기록 → A 앱을 열지 않아도 체크인 알림이 오지 않음, 30분 안팎으로 A 위젯에 반영 — D |
