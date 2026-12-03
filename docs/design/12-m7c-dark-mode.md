# 설계 12. M7-3 — 다크 모드 "밤 종이" (P1)

> 로드맵: [08-tech-roadmap.md](../planning/08-tech-roadmap.md) 3절 M7 ③. 근거: F-S03(결정 2026-12-02, 구 Q-17), 색 = [13-design-guide.md](../planning/13-design-guide.md) 2절 다크 표, 시안 = [12-design-paper-ink-v3.html](../planning/12-design-paper-ink-v3.html) v3.3. 검증: REQ-NF-07·REQ-ST-03, TC-NF-10~13·TC-ST-04. 작성 2026-12-02.

## 1. 범위 (붙는 곳)
| 항목 | 붙는 곳 | 동작 |
|---|---|---|
| 화면 모드 선택 | 설정(S-13) "화면" 묶음(맨 위) | [시스템 따라 / 밝게 / 어둡게] 세 칸, 기본 = 시스템 따라. 바로 적용, 앱을 다시 켜도 유지 |
| 어두운 색 | 앱 전체 | 디자인 가이드 다크 토큰. 주 버튼(`ink` 바탕)은 글자를 `paper`로 뒤집는다 |
| 홈 화면 위젯 | W-01·W-02 | 그림은 항상 밝은 색(가이드 결정) |

## 2. 방식 (구현 결정)
- **팔레트 객체**: `AppPalette`(토큰 값 묶음) `light`·`dark` 두 개. `AppColors.x`는 상수가 아니라 **지금 팔레트의 값을 돌려주는 getter**(`AppColors.current`). `AppText` 스타일도 getter. 그래서 기존 화면 코드는 `AppColors.pen` 그대로 쓰고, 상수 문맥(`const`)에서만 빠진다.
- **전환**: `App`이 설정값(+ 시스템 밝기)으로 팔레트를 고르고 `AppColors.current`를 바꾼 뒤, 홈 아래 트리를 `KeyedSubtree(ValueKey(brightness))`로 다시 만든다(색이 바뀌면 화면 상태는 처음부터 — 모드 전환은 드물어 허용). `ThemeData`도 같은 팔레트로 `AppTheme.of(palette)`.
- **주 버튼 글자**: `AppColors.onInk`(밝게 = 흰색, 어둡게 = `paper`). 흰 글자를 쓰던 곳(`Colors.white` on ink/pen)은 `onInk`/`onPen`.
- **위젯 그림**: `widget_images.dart`는 `AppPalette.light`를 직접 쓴다(앱 모드와 무관).
- **저장**: `settings.theme_mode` TEXT `system|light|dark`, 기본 `system` — **스키마 v4**(addColumn). 백업 복원은 기존 규칙(새 버전 파일 거부, 옛 파일은 마이그레이션).
- 시스템 밝기 변경은 `MediaQuery.platformBrightnessOf`로 따라간다.

## 3. 구조
```
lib/app/theme/app_colors.dart   AppPalette(light/dark) + AppColors getter(current) + onInk/onPen
lib/app/theme/app_text.dart     const → getter
lib/app/theme/app_theme.dart    AppTheme.of(palette, brightness)
lib/app/app.dart                모드 → 팔레트 선택, KeyedSubtree
lib/data/db/tables.dart         themeMode (v4) / app_database.dart schemaVersion 4
lib/data/repos/settings_repo.dart  setThemeMode
lib/features/settings/settings_page.dart  "화면" 묶음
lib/features/widgets/widget_images.dart   AppPalette.light 고정
```

## 4. 완료 기준
| ID | 기준 |
|---|---|
| C1 | analyze 0 |
| C2 | 공통 파일(테마·DB 스키마) 변경 → **전체 테스트** + 새 TC(마이그레이션 v3→v4, 모드 저장·적용, 위젯 그림 밝게) |
| C3 | 디버그 빌드, 에뮬레이터에서 밝게/어둡게/시스템 따라 전환과 주요 화면(오늘·Weekly·입력 시트·월간·통계·설정) 어둡게 확인(E) — 글자가 안 보이거나 흰 칸이 남는 곳 없음 |
| C4 | 기획·요구사항·기능 명세·데이터 모델 문서 갱신 |
