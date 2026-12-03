import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/features/settings/backup_password_dialog.dart';

/// 설계 25 2.2절: 백업 비밀번호 창 (TC-SC-12).
void main() {
  Future<Future<String?>> open(WidgetTester tester, {required bool confirm}) async {
    late Future<String?> result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(builder: (context) => TextButton(onPressed: () => result = askBackupPassword(context, confirm: confirm), child: const Text('열기'))),
    ));
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    return result;
  }

  bool okEnabled(WidgetTester tester) => tester.widget<TextButton>(find.byKey(const ValueKey('backup-pw-ok'))).onPressed != null;

  testWidgets('내보내기: 짧거나 두 칸이 다르면 저장 꺼짐, 맞으면 값 반환 (TC-SC-12)', (tester) async {
    final result = await open(tester, confirm: true);
    expect(find.textContaining('잊으면 이 백업은 복원할 수 없어요'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('backup-pw')), 'abc');
    await tester.enterText(find.byKey(const ValueKey('backup-pw2')), 'abc');
    await tester.pump();
    expect(okEnabled(tester), isFalse);
    await tester.enterText(find.byKey(const ValueKey('backup-pw')), 'abcd');
    await tester.enterText(find.byKey(const ValueKey('backup-pw2')), 'abce');
    await tester.pump();
    expect(okEnabled(tester), isFalse);
    expect(find.text('비밀번호가 서로 달라요'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('backup-pw2')), 'abcd');
    await tester.pump();
    expect(okEnabled(tester), isTrue);
    await tester.tap(find.byKey(const ValueKey('backup-pw-ok')));
    await tester.pumpAndSettle();
    expect(await result, 'abcd');
  });

  testWidgets('복원: 한 칸, 취소하면 null', (tester) async {
    final result = await open(tester, confirm: false);
    expect(find.byKey(const ValueKey('backup-pw2')), findsNothing);
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(await result, isNull);
  });
}
