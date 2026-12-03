import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/time/week_of_month.dart';

void main() {
  group('weekStartOf (주 시작 일요일)', () {
    test('2026-12-03(목) → 2026-11-29(일)', () {
      expect(weekStartOf(DateTime(2026, 12, 3)), DateTime(2026, 11, 29));
    });

    test('일요일 자신은 그대로', () {
      expect(weekStartOf(DateTime(2026, 11, 29)), DateTime(2026, 11, 29));
    });

    test('토요일 → 같은 주 일요일', () {
      expect(weekStartOf(DateTime(2026, 12, 5)), DateTime(2026, 11, 29));
    });
  });

  group('weekOfMonth (목요일 규칙, 주 시작 일요일)', () {
    test('2026-11-29 ~ 12-05 주 → 2026년 12월 1주차', () {
      for (var d = 29; d <= 30; d++) {
        expect(weekOfMonth(DateTime(2026, 11, d)), (year: 2026, month: 12, index: 1));
      }
      for (var d = 1; d <= 5; d++) {
        expect(weekOfMonth(DateTime(2026, 12, d)), (year: 2026, month: 12, index: 1));
      }
    });

    test('2026-12-27 ~ 2027-01-02 주 (목 12/31) → 2026년 12월 5주차', () {
      expect(weekOfMonth(DateTime(2026, 12, 27)), (year: 2026, month: 12, index: 5));
      expect(weekOfMonth(DateTime(2027, 1, 2)), (year: 2026, month: 12, index: 5));
    });

    test('2027-01-31 ~ 02-06 주 (목 2/4) → 2027년 2월 1주차', () {
      expect(weekOfMonth(DateTime(2027, 1, 31)), (year: 2027, month: 2, index: 1));
    });

    test('2026-11-01(일) ~ 11-07 주 (목 11/5) → 2026년 11월 1주차', () {
      expect(weekOfMonth(DateTime(2026, 11, 1)), (year: 2026, month: 11, index: 1));
    });

    test('연말 걸침: 2027-12-26(일) 주 (목 12/30) → 2027년 12월 5주차', () {
      expect(weekOfMonth(DateTime(2027, 12, 26)), (year: 2027, month: 12, index: 5));
      expect(weekOfMonth(DateTime(2028, 1, 1)), (year: 2027, month: 12, index: 5));
    });
  });

  group('주 시작 월요일 (ISO 8601과 동일)', () {
    test('2026-12-31(목) → 주 시작 2026-12-28, 12월 5주차', () {
      expect(weekStartOf(DateTime(2026, 12, 31), weekStart: DateTime.monday), DateTime(2026, 12, 28));
      expect(weekOfMonth(DateTime(2026, 12, 31), weekStart: DateTime.monday), (year: 2026, month: 12, index: 5));
    });

    test('일요일은 그 주의 마지막 날', () {
      expect(weekStartOf(DateTime(2026, 12, 6), weekStart: DateTime.monday), DateTime(2026, 11, 30));
    });
  });

  group('그 밖의 주 시작 요일·입력', () {
    test('주 시작 수요일: 2026-12-01(화) → 2026-11-25', () {
      expect(weekStartOf(DateTime(2026, 12, 1), weekStart: DateTime.wednesday), DateTime(2026, 11, 25));
    });

    test('주 시작 월요일 연 경계: 2027-01-03(일) → 2026-12-28, 2026년 12월 5주차', () {
      expect(weekStartOf(DateTime(2027, 1, 3), weekStart: DateTime.monday), DateTime(2026, 12, 28));
      expect(weekOfMonth(DateTime(2027, 1, 3), weekStart: DateTime.monday), (year: 2026, month: 12, index: 5));
    });

    test('2027-01-31 ~ 02-06 주의 마지막 날도 2월 1주차', () {
      expect(weekOfMonth(DateTime(2027, 2, 6)), (year: 2027, month: 2, index: 1));
    });

    test('UTC 입력은 로컬 날짜 기준', () {
      final local = DateTime(2026, 12, 3, 0, 30);
      expect(weekStartOf(local.toUtc()), DateTime(2026, 11, 29));
      expect(weekOfMonth(local.toUtc()), (year: 2026, month: 12, index: 1));
    });
  });

  test('thursdayOfWeek', () {
    expect(thursdayOfWeek(DateTime(2026, 11, 29)), DateTime(2026, 12, 3));
    expect(thursdayOfWeek(DateTime(2026, 12, 6), weekStart: DateTime.monday), DateTime(2026, 12, 3));
  });
}
