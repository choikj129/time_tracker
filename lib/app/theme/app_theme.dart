import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_shape.dart';
import 'app_text.dart';

/// 디자인 가이드(docs/planning/13-design-guide.md)를 ThemeData로 조립한다.
abstract final class AppTheme {
  /// 밝은 테마 (기존 호출 호환).
  static ThemeData light() => of(AppPalette.light);

  /// 팔레트로 테마 만들기 (다크 모드, 설계 12). [AppColors.current]도 같은 팔레트여야 한다.
  static ThemeData of(AppPalette p) {
    final prev = AppColors.current;
    AppColors.current = p;
    try {
      return _build(p);
    } finally {
      AppColors.current = prev;
    }
  }

  static ThemeData _build(AppPalette p) {
    final scheme = ColorScheme(
      brightness: p.brightness,
      onSecondary: AppColors.onInk,
      onError: AppColors.onInk,
      primary: AppColors.pen,
      onPrimary: AppColors.onPen,
      secondary: AppColors.pencil,
      error: AppColors.red,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
      outline: AppColors.rule,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      canvasColor: AppColors.paper,
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: AppColors.paper, modalBackgroundColor: AppColors.paper),
      dialogTheme: DialogThemeData(backgroundColor: AppColors.card),
      snackBarTheme: SnackBarThemeData(backgroundColor: AppColors.ink, contentTextStyle: TextStyle(color: AppColors.onInk)),
      colorScheme: scheme,
      fontFamily: AppText.fontFamily,
      scaffoldBackgroundColor: AppColors.paper,
      dividerColor: AppColors.rule,
      textTheme: TextTheme(
        titleLarge: AppText.pageTitle,
        titleMedium: AppText.goalTitle,
        bodyMedium: AppText.body,
        labelSmall: AppText.label,
      ),
      // 입력칸 예시 글자는 soft — 실제 값(ink)과 구분 (디자인 가이드 1절)
      inputDecorationTheme: InputDecorationTheme(hintStyle: TextStyle(color: AppColors.soft)),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.card))),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.paper,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 58,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11.5,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w400,
            color: states.contains(WidgetState.selected) ? AppColors.ink : AppColors.sub,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected) ? AppColors.ink : AppColors.sub,
          ),
        ),
      ),
    );
  }
}
