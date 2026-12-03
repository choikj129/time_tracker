import 'dart:ui' show Brightness;

import 'package:flutter/painting.dart';

/// 색 토큰 묶음 (밝게 "종이 잉크" / 어둡게 "밤 종이"). 값의 기준: docs/planning/13-design-guide.md 2절.
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.paper,
    required this.card,
    required this.ink,
    required this.sub,
    required this.rule,
    required this.pen,
    required this.pencil,
    required this.red,
    required this.soft,
    required this.washFocus,
    required this.washWaste,
    required this.washNeutral,
    required this.recFocus,
    required this.recWaste,
    required this.recNeutral,
    required this.tintBlue,
    required this.tintPink,
    required this.note,
    required this.highlight,
    required this.today,
    required this.onInk,
    required this.onPen,
  });

  final Brightness brightness;
  final Color paper, card, ink, sub, rule, pen, pencil, red, soft;
  final Color washFocus, washWaste, washNeutral, recFocus, recWaste, recNeutral, tintBlue, tintPink, note, highlight, today;

  /// `ink` 바탕(주 버튼·안내) 위 글자.
  final Color onInk;

  /// `pen` 바탕(오늘 동그라미·체크한 칸) 위 글자.
  final Color onPen;

  static const light = AppPalette(
    brightness: Brightness.light,
    paper: Color(0xFFF6F7F4),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF22252A),
    sub: Color(0xFF6B7079),
    rule: Color(0xFFE3E5E0),
    pen: Color(0xFF1F3A5F),
    pencil: Color(0xFF80858A),
    red: Color(0xFFC8102E),
    soft: Color(0xFFA9ADA6),
    washFocus: Color.fromRGBO(140, 196, 255, .42),
    washWaste: Color.fromRGBO(255, 150, 180, .42),
    washNeutral: Color.fromRGBO(169, 173, 166, .26),
    recFocus: Color(0xFFDCE7F3),
    recWaste: Color(0xFFF9DDE4),
    recNeutral: Color(0xFFECEDEA),
    tintBlue: Color(0xFFE7F0FB),
    tintPink: Color(0xFFFCE9EF),
    note: Color(0xFFFFF5C2),
    highlight: Color.fromRGBO(255, 222, 70, .6),
    today: Color.fromRGBO(31, 58, 95, .07),
    onInk: Color(0xFFFFFFFF),
    onPen: Color(0xFFFFFFFF),
  );

  /// 다크 모드 "밤 종이" (확정 2026-12-02, 설계 12).
  static const dark = AppPalette(
    brightness: Brightness.dark,
    paper: Color(0xFF1C1D1B),
    card: Color(0xFF262825),
    ink: Color(0xFFE8E9E4),
    sub: Color(0xFF9DA1A8),
    rule: Color(0xFF3A3D39),
    pen: Color(0xFF8FB3E0),
    pencil: Color(0xFF8E9399),
    red: Color(0xFFFF6B7F),
    soft: Color(0xFF7D817A),
    washFocus: Color.fromRGBO(110, 160, 230, .28),
    washWaste: Color.fromRGBO(255, 110, 140, .26),
    washNeutral: Color.fromRGBO(169, 173, 166, .16),
    recFocus: Color(0xFF2A3A50),
    recWaste: Color(0xFF4A2A33),
    recNeutral: Color(0xFF30322F),
    tintBlue: Color(0xFF23303F),
    tintPink: Color(0xFF3A2730),
    note: Color(0xFF3A3422),
    highlight: Color.fromRGBO(255, 210, 80, .38),
    today: Color.fromRGBO(143, 179, 224, .09),
    onInk: Color(0xFF1C1D1B),
    onPen: Color(0xFF1C1D1B),
  );
}

/// 지금 화면 모드의 색. 화면 코드는 `AppColors.pen`처럼 쓴다(상수가 아니므로 `const` 안에서는 못 씀, 설계 12).
abstract final class AppColors {
  /// 앱(App)이 모드에 맞게 바꾼다. 홈 화면 위젯 그림은 [AppPalette.light]를 직접 쓴다.
  static AppPalette current = AppPalette.light;

  static Color get paper => current.paper;
  static Color get card => current.card;
  static Color get ink => current.ink;
  static Color get sub => current.sub;
  static Color get rule => current.rule;

  /// 기본색(남색): 집중 기록, 진행 막대, 선택 테두리, 오늘 날짜.
  static Color get pen => current.pen;

  /// 목표 블록(점선).
  static Color get pencil => current.pencil;

  /// 낭비 기록, 현재 시각 선, 타이머 점.
  static Color get red => current.red;

  /// 일반 기록.
  static Color get soft => current.soft;

  // 오늘 보기 타임라인 형광펜 바탕
  static Color get washFocus => current.washFocus;
  static Color get washWaste => current.washWaste;
  static Color get washNeutral => current.washNeutral;

  // Weekly 기록 블록 채움
  static Color get recFocus => current.recFocus;
  static Color get recWaste => current.recWaste;
  static Color get recNeutral => current.recNeutral;

  // 오늘 집중/낭비 합계 칸
  static Color get tintBlue => current.tintBlue;
  static Color get tintPink => current.tintPink;

  /// 확인 안 한 목표 띠.
  static Color get note => current.note;

  /// 선택된 탭·필터 형광펜 밑줄.
  static Color get highlight => current.highlight;

  /// Weekly 오늘 열 바탕.
  static Color get today => current.today;

  /// `ink` 바탕 위 글자 / `pen` 바탕 위 글자.
  static Color get onInk => current.onInk;
  static Color get onPen => current.onPen;

  /// 카테고리 색 선택지 (종류별 6색). 집중 = 파랑 계열. 두 모드 같은 값.
  static const categoryFocus = <Color>[
    Color(0xFF1F3A5F),
    Color(0xFF2F6FD1),
    Color(0xFF4A9BE0),
    Color(0xFF2C8C99),
    Color(0xFF5560C9),
    Color(0xFF7C9CC4),
  ];
}
