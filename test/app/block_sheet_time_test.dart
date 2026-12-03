import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/app/widgets/common.dart';
import 'package:time_tracker/features/diary/widgets/block_sheet.dart';

/// 시트의 끝 시각 보정 (04-m1-weekly 5.17절).
void main() {
  test('끝이 시작보다 늦으면 그대로', () {
    expect(endAfter(DateTime(2026, 12, 1, 13), DateTime(2026, 12, 1, 16)), DateTime(2026, 12, 1, 16));
  });

  test('23:00 – 04:00 (하루 끝 = 하루 시작 시각)', () {
    // 시트는 04:00을 같은 논리적 날짜의 04:00(= 시작보다 이름)으로 만든다 → 다음 날 04:00
    expect(endAfter(DateTime(2026, 12, 1, 23), DateTime(2026, 12, 1, 4)), DateTime(2026, 12, 2, 4));
  });

  test('03:00 – 05:00 처럼 경계를 넘는 블록', () {
    expect(endAfter(DateTime(2026, 12, 2, 3), DateTime(2026, 12, 1, 5)), DateTime(2026, 12, 2, 5));
  });

  test('직접 입력 시각은 기록 단위에 맞춘다 (TC-BS-18, 5.18절)', () {
    const t = TimeOfDay(hour: 8, minute: 40);
    expect(snapTimeOfDay(t, 60), const TimeOfDay(hour: 9, minute: 0));
    expect(snapTimeOfDay(const TimeOfDay(hour: 8, minute: 29), 60), const TimeOfDay(hour: 8, minute: 0));
    expect(snapTimeOfDay(const TimeOfDay(hour: 8, minute: 44), 30), const TimeOfDay(hour: 8, minute: 30));
    expect(snapTimeOfDay(const TimeOfDay(hour: 8, minute: 44), 10), const TimeOfDay(hour: 8, minute: 40));
    expect(snapTimeOfDay(const TimeOfDay(hour: 23, minute: 40), 60), const TimeOfDay(hour: 0, minute: 0));
    expect(snapTimeOfDay(const TimeOfDay(hour: 10, minute: 0), 60), const TimeOfDay(hour: 10, minute: 0));
  });

  test('같은 시각은 거절(시작 그대로)', () {
    final s = DateTime(2026, 12, 1, 13);
    expect(endAfter(s, DateTime(2026, 12, 1, 13)), s);
    expect(endAfter(s, DateTime(2026, 12, 2, 13)), s);
  });

  testWidgets('시트 위 안내는 오버레이에 (TC-BS-20)', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (ctx) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: ctx,
              builder: (sheet) => SizedBox(height: 400, child: Center(child: TextButton(onPressed: () => showToast(sheet, '끝 시각은 시작과 달라야 해요'), child: const Text('확인')))),
            ),
            child: const Text('열기'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pump();
    expect(find.text('끝 시각은 시작과 달라야 해요'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    // 안내는 누름을 막지 않는다(IgnorePointer) — 뒤의 시트 버튼은 그대로 눌린다
    expect(find.text('끝 시각은 시작과 달라야 해요').hitTestable(), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('끝 시각은 시작과 달라야 해요'), findsNothing);
  });

  testWidgets('페이지에서는 기존 SnackBar', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Builder(builder: (ctx) => TextButton(onPressed: () => showToast(ctx, '저장했어요'), child: const Text('저장')))),
    ));
    await tester.tap(find.text('저장'));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
