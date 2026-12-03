import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/time/day_boundary.dart';

void main() {
  group('logicalDateOf', () {
    test('03:59는 전날 (하루 시작 04시)', () {
      expect(logicalDateOf(DateTime(2026, 12, 2, 3, 59)), DateTime(2026, 12, 1));
    });

    test('04:00은 그날', () {
      expect(logicalDateOf(DateTime(2026, 12, 2, 4, 0)), DateTime(2026, 12, 2));
    });

    test('하루 시작 0시면 00:30도 그날', () {
      expect(logicalDateOf(DateTime(2026, 12, 2, 0, 30), dayStartHour: 0), DateTime(2026, 12, 2));
    });

    test('월 경계: 1일 02시는 전달 말일', () {
      expect(logicalDateOf(DateTime(2026, 12, 1, 2, 0)), DateTime(2026, 11, 30));
    });

    test('연 경계: 1월 1일 03시는 전년 12월 31일', () {
      expect(logicalDateOf(DateTime(2027, 1, 1, 3, 0)), DateTime(2026, 12, 31));
    });

    test('윤년 3월 1일 01시는 2월 29일', () {
      expect(logicalDateOf(DateTime(2028, 3, 1, 1, 0)), DateTime(2028, 2, 29));
    });

    test('하루 시작 23시: 23:30은 그날, 22:59는 전날', () {
      expect(logicalDateOf(DateTime(2026, 12, 2, 23, 30), dayStartHour: 23), DateTime(2026, 12, 2));
      expect(logicalDateOf(DateTime(2026, 12, 2, 22, 59), dayStartHour: 23), DateTime(2026, 12, 1));
    });

    test('UTC 입력은 로컬로 바꿔 계산한다', () {
      for (final local in [DateTime(2026, 12, 2, 3, 59), DateTime(2026, 12, 2, 4, 0), DateTime(2026, 12, 2, 23, 0)]) {
        expect(logicalDateOf(local.toUtc()), logicalDateOf(local));
        expect(logicalDateOf(local.toUtc()).isUtc, isFalse);
      }
    });
  });

  group('dateKey', () {
    test('dateKeyOf / dateFromKey 왕복', () {
      expect(dateKeyOf(DateTime(2026, 12, 1)), 20261201);
      expect(dateFromKey(20261201), DateTime(2026, 12, 1));
      expect(dateFromKey(dateKeyOf(DateTime(2027, 2, 28))), DateTime(2027, 2, 28));
    });

    test('dateKeyOf는 UTC 입력도 로컬 날짜 기준', () {
      final local = DateTime(2026, 12, 1, 0, 30);
      expect(dateKeyOf(local.toUtc()), 20261201);
    });

    test('monthKeyOf', () {
      expect(monthKeyOf(2026, 12), 202612);
      expect(monthKeyOf(2027, 1), 202701);
    });
  });
}
