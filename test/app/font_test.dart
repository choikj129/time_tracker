import 'package:time_tracker/app/theme/app_colors.dart';
import 'package:time_tracker/app/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/main.dart';

/// C7: Pretendard 글꼴 포함. 설계: docs/design/03-m0-setup.md 7절.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const files = [
    'assets/fonts/pretendard/Pretendard-Regular.otf',
    'assets/fonts/pretendard/Pretendard-Medium.otf',
    'assets/fonts/pretendard/Pretendard-SemiBold.otf',
    'assets/fonts/pretendard/Pretendard-Bold.otf',
  ];

  test('pubspec에 등록한 Pretendard 4개 굵기를 FontLoader로 불러온다', () async {
    final loader = FontLoader('Pretendard');
    for (final f in files) {
      final data = await rootBundle.load(f);
      expect(data.lengthInBytes, greaterThan(1000000), reason: f);
      loader.addFont(Future.value(data));
    }
    await loader.load();
  });

  test('OFL 라이선스가 라이선스 목록에 등록된다', () async {
    registerFontLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    final pretendard = entries.where((e) => e.packages.contains('Pretendard'));
    expect(pretendard, isNotEmpty);
    final text = pretendard.first.paragraphs.map((p) => p.text).join('\n');
    expect(text, contains('SIL Open Font License'));
  });

  test('입력칸 예시 글자는 soft (TC-NF-09)', () {
    expect(AppTheme.light().inputDecorationTheme.hintStyle?.color, AppColors.soft);
  });
}
