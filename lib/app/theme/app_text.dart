import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// 글자 토큰. 기준: docs/planning/13-design-guide.md 3절.
abstract final class AppText {
  static const fontFamily = 'Pretendard';

  /// 시각·합계·타이머용 고정폭 숫자.
  static const tabular = [FontFeature.tabularFigures()];

  static TextStyle get pageTitle => TextStyle(fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: AppColors.ink);
  static TextStyle get sheetTitle => TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: AppColors.ink, fontFeatures: tabular);
  static TextStyle get goalTitle => TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: -0.4, color: AppColors.pen);
  static TextStyle get value => TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink, fontFeatures: tabular);
  static TextStyle get body => TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: -0.2, color: AppColors.ink);
  static TextStyle get label => TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.sub);
  static const blockLabel = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: -0.2);
  static const weeklyBlockLabel = TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, letterSpacing: -0.3);
  static TextStyle get timeTick => TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.sub, fontFeatures: tabular);
}
