import 'dart:ui' show Brightness;

import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// 모서리 토큰. 기준: docs/planning/13-design-guide.md 4절.
abstract final class AppRadius {
  static const double card = 16;
  static const double sheet = 22; // 시트 위쪽
  static const double sticker = 14; // 카테고리 스티커·목표/기록 선택 (14~16)
  static const double pill = 999; // 알약 버튼·칩·타이머 바 (완전 둥근)
  static const double weeklyBlock = 6;
  static const double timelineBlock = 10; // 오른쪽 모서리만
}

/// 그림자 토큰. 기준: 디자인 가이드 4절, 값은 확정 시안 v3.2(12-design-paper-ink-v3.html).
abstract final class AppShadow {
  /// 카드: 0 1px 2px rgba(34,37,42,.06)
  /// 어둡게(밤 종이)는 그림자 대신 밝은 면으로 구분 (설계 12).
  static List<BoxShadow> get card => AppColors.current.brightness == Brightness.dark ? const [] : const [BoxShadow(color: Color(0x0F22252A), offset: Offset(0, 1), blurRadius: 2)];

  /// 떠 있는 요소(타이머 바): 0 4px 14px rgba(34,37,42,.12)
  static List<BoxShadow> get floating => AppColors.current.brightness == Brightness.dark ? const [BoxShadow(color: Color(0x66000000), offset: Offset(0, 4), blurRadius: 14)] : const [BoxShadow(color: Color(0x1F22252A), offset: Offset(0, 4), blurRadius: 14)];

  /// 시트: 0 -8px 24px rgba(34,37,42,.16)
  static List<BoxShadow> get sheet => AppColors.current.brightness == Brightness.dark ? const [BoxShadow(color: Color(0x80000000), offset: Offset(0, -8), blurRadius: 24)] : const [BoxShadow(color: Color(0x2922252A), offset: Offset(0, -8), blurRadius: 24)];
}
