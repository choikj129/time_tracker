# 설계 18. M7-8 — 앱 잠금 (F-S04, P1, Android)

> 근거: [04-feature-spec.md](../planning/04-feature-spec.md) "F-S04 앱 잠금(생체인증) P1", [09-wireframes.html](../planning/09-wireframes.html) S-13 "4 화면 — 다크 모드, 생체 인증 잠금", 순서 결정 2026-12-02. 검증: REQ-ST-04, TC-ST-05~09. 작성 2026-12-02.

## 1. 범위
- **붙는 곳**: S-13 설정 > 화면 묶음(시안 S-13 4번 "앱 잠금 OFF"). 다이어리에 없는 독립 화면이 아니라, 앱을 열 때 다이어리 위를 덮는 잠금 막이다.
- 켜면 앱을 **처음 열 때**와 **1분 이상 다른 앱·홈에 있다 돌아올 때** 잠금 막이 다이어리를 가린다. [잠금 해제] → 기기 인증(지문·얼굴, 안 되면 기기 PIN·패턴·비밀번호).
- **앱 잠금은 앱 화면만 가린다**(결정 2026-12-03, 구 Q-22): 홈 위젯·알림 내용은 잠금과 무관하게 보인다. 기기 잠금 화면에서 숨기려면 안드로이드 설정 > 알림 > 민감한 알림 숨기기.
- 잠금 중에도 알림 버튼(✓ 했어요·멈추기)·위젯 버튼은 지금처럼 동작한다(앱 화면을 열지 않는 배경 처리라서). 알림·위젯을 눌러 앱이 열리면 그 페이지로 이동은 하되 잠금 막 뒤에 있다.
- 제외: 최근 앱 미리보기 가리기(FLAG_SECURE — 스크린샷까지 막혀 기록 공유가 불편), 앱 자체 PIN, iOS(Face ID 문구 Info.plist는 iOS 대응 때).

## 2. 동작
| 상황 | 동작 |
|---|---|
| 설정 > 화면 > [앱 잠금] 켜기 | 기기 인증 가능 여부 확인 → 불가면 안내 "기기에 화면 잠금(지문·PIN 등)을 먼저 설정해 주세요", 꺼진 채. 가능하면 인증 1회 → 성공 시 켜짐, 취소·실패 시 꺼진 채 |
| 끄기 | 인증 성공해야 꺼짐(옆 사람이 끄지 못하게) |
| 앱 시작 | 설정을 읽어 잠금 켜짐이면 잠금 막 → 자동으로 인증 창 1회 |
| 백그라운드(`paused`/`hidden`) → 복귀(`resumed`) | 나가 있던 시간 ≥ 60초면 잠금. 60초 미만(파일 고르기·공유 창·권한 창·잠깐 전환)은 그대로 |
| 잠금 막 [잠금 해제] | 인증 → 성공이면 막 사라짐(다이어리 상태 유지), 실패·취소면 그대로 |
| 기기 잠금이 사라짐(잠금 켠 뒤 기기 화면 잠금을 해제) | 인증 불가 → 막을 풀고 앱 잠금을 끄고 안내 "기기 잠금이 없어 앱 잠금을 껐어요"(데이터에 영영 못 들어가는 것 방지) |
| 우리 인증 창이 떠 있는 동안 | 기기 PIN 화면이 별도 화면이라 `paused`가 되지만 잠금 시간 계산에서 뺀다 |

## 3. 구조
- **데이터**: `settings.app_lock` BOOL 기본 false — 스키마 **v5**(`from < 5` → addColumn). 백업·복원에 함께 들어간다(설정 행 통째).
- **인증 포트** `lib/services/app_auth.dart`: `abstract class AppAuthenticator { Future<bool> isSupported(); Future<bool> authenticate(String reason); }`, 구현 `LocalAuthenticator`(`local_auth` 3.x, `biometricOnly: false`, `persistAcrossBackgrounding: true`, 예외는 false), 테스트용 `FakeAuthenticator`. `authenticatorProvider`로 주입.
- **잠금 막** `lib/app/app_lock.dart`: `AppLockGate`(ConsumerStatefulWidget + `WidgetsBindingObserver`)를 `MaterialApp.builder`에서 navigator 위에 둔다 → 모든 페이지·시트·창을 덮는다. 잠금 중 다이어리는 `Offstage` 대신 `Stack` 아래에 두고 `ExcludeSemantics`+`TickerMode(false)`, 막은 불투명 `paper` 바탕.
  - 첫 설정값이 들어올 때 `_locked = appLock`(이후 설정이 켜져도 바로 잠그지 않음 — 켤 때 이미 인증했으므로).
  - 시간은 `clockProvider`로 재서 테스트 가능.
- **잠금 화면**(디자인 가이드 종이 잉크): 가운데 🔒(`Icons.lock_outline`, ink 48) · "타임트래커" `pageTitle` · "잠겨 있어요" `label` · `FilledButton` [잠금 해제](key `unlock`). 다크 모드 팔레트를 따른다.
- **설정**: 화면 묶음 ThemeModePicker 아래 `SwitchListTile`(key `app-lock`) "앱 잠금" / 부제 "앱을 열 때 지문·얼굴이나 기기 잠금으로 확인해요".
- **Android**: `MainActivity : FlutterFragmentActivity`(BiometricPrompt 필요), 매니페스트 `USE_BIOMETRIC` 권한. minSdk는 Flutter 기본(24). Android 8 이하의 AppCompat 테마 요구는 이 앱이 쓰지 않는 하위 기기용이라 적용하지 않는다(실사용 기기 Android 14+).
- **의존성 추가**: `local_auth: ^3.0.2` (Flutter 공식 패키지, 오프라인, 계정·서버 없음).

## 4. 완료 기준
| ID | 기준 |
|---|---|
| C1 | analyze 0, 전체 테스트(스키마 변경 = 공통 파일), 디버그 빌드 |
| C2 | 켜기·끄기(성공·실패·미지원), 시작 잠금·해제, 60초 기준 복귀 잠금, 기기 잠금 없어짐 처리 / ST 카테고리 테스트 + 마이그레이션 v4→v5 |
| C3 | 에뮬레이터: 기기 PIN 설정 후 켜기 → 앱 다시 열기 → 잠금 화면 → PIN으로 해제 |
