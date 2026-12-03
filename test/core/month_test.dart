import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker/core/month.dart';
import 'package:time_tracker/core/time/day_boundary.dart';

/// 05-m2-monthly 6절 C4.
void main() {
  group('weeksOfMonth (목요일 규칙)', () {
    test('2026년 12월: 5주 (11/29 ~ 12/27 시작)', () {
      final w = weeksOfMonth(2026, 12);
      expect(w.first, DateTime(2026, 11, 29));
      expect(w.last, DateTime(2026, 12, 27));
      expect(w, hasLength(5));
    });

    test('2027년 2월: 4주', () {
      expect(weeksOfMonth(2027, 2), hasLength(4));
      expect(weeksOfMonth(2027, 2).first, DateTime(2027, 1, 31));
    });

    test('연 경계: 2027년 1월은 1/3 주부터 (12/27 주는 12월)', () {
      expect(weeksOfMonth(2027, 1).first, DateTime(2027, 1, 3));
    });

    test('주 시작 월요일', () {
      final w = weeksOfMonth(2026, 12, weekStart: DateTime.monday);
      expect(w.first, DateTime(2026, 11, 30));
      expect(w.last, DateTime(2026, 12, 28));
    });
  });

  group('달력 격자', () {
    test('2026년 12월 (일요일 시작): 5줄, 첫 칸 11/29, 마지막 칸 1/2', () {
      final g = monthGrid(2026, 12);
      expect(g, hasLength(5));
      expect(g.first.first, DateTime(2026, 11, 29));
      expect(g.last.last, DateTime(2027, 1, 2));
      expect(g.every((r) => r.length == 7), isTrue);
    });

    test('2026년 5월 (일요일 시작): 6줄', () {
      expect(monthGrid(2026, 5), hasLength(6));
    });

    test('일수·지난 날 수', () {
      expect(daysInMonth(2028, 2), 29);
      expect(elapsedDays(2026, 12, DateTime(2026, 12, 10)), 10);
      expect(elapsedDays(2026, 11, DateTime(2026, 12, 10)), 30);
      expect(elapsedDays(2027, 1, DateTime(2026, 12, 10)), 0);
    });
  });

  group('챌린지 연속일', () {
    final today = DateTime(2026, 12, 10);

    test('오늘 체크했으면 오늘부터', () {
      expect(challengeStreak({20261210, 20261209, 20261208, 20261206}, today, dateKeyOf), 3);
    });

    test('오늘 체크 전이면 어제부터', () {
      expect(challengeStreak({20261209, 20261208}, today, dateKeyOf), 2);
    });

    test('어제도 없으면 0', () {
      expect(challengeStreak({20261207}, today, dateKeyOf), 0);
    });

    test('달을 넘어 이어짐', () {
      expect(challengeStreak({20261201, 20261130}, DateTime(2026, 12, 1), dateKeyOf), 2);
    });
  });

  group('SMART 가용 시간·집중시간 단계', () {
    test('일주일 N시간 × 주 수 우선, 없으면 매일 × 일수', () {
      expect(availableMinutes(weeklyMinutes: 12 * 60, dailyMinutes: 120, weekCount: 5, dayCount: 31), 60 * 60);
      expect(availableMinutes(dailyMinutes: 120, weekCount: 5, dayCount: 31), 62 * 60);
      expect(availableMinutes(weekCount: 5, dayCount: 31), isNull);
    });

    test('단계 경계', () {
      expect([0, 1, 60, 61, 180, 181, 300, 301].map(focusLevel), [0, 1, 1, 2, 2, 3, 3, 4]);
    });

    test('monthKey', () {
      expect(monthOfKey(202612), (year: 2026, month: 12));
    });
  });

  group('1차 검증 보강 (4.8절)', () {
    test('월 비율: 값이 있는 주만 분자·분모', () {
      final r = monthRateSums([(600, 60, 600, null), (1500, 300, null, 120), (900, 0, null, null)]);
      expect((r.focusForRate, r.target, r.hasTarget), (600, 600, true));
      expect((r.wasteForRate, r.limit, r.hasLimit), (300, 120, true));
      final none = monthRateSums([(100, 10, null, null)]);
      expect((none.hasTarget, none.hasLimit), (false, false));
    });

    test('연속일 기준 날: 이번 달 오늘, 지난 달 말일, 미래 달 null', () {
      expect(streakAnchor(2026, 12, DateTime(2026, 12, 10)), DateTime(2026, 12, 10));
      expect(streakAnchor(2026, 11, DateTime(2026, 12, 10)), DateTime(2026, 11, 30));
      expect(streakAnchor(2027, 1, DateTime(2026, 12, 10)), isNull);
      expect(challengeStreak({20261129, 20261130}, DateTime(2026, 11, 30), dateKeyOf), 2);
    });

    test('30분 단위 반올림', () {
      expect([0, 14, 15, 44, 45, 100].map(roundTo30), [0, 0, 30, 30, 60, 90]);
    });

    test('SMART 근거: M·A(⚠)·R·T', () {
      String f(int m) => '${m ~/ 60}h';
      final n = smartEvidence(hasTarget: true, hasDeadline: false, deadlineLabel: null, estMinutes: 3600, availableMinutes: 3000, parentGoal: '취업', formatMinutes: f);
      expect(n[0].text, isNull);
      expect(n[1].text, '✓ 수치 목표 입력됨');
      expect((n[2].text, n[2].warn), ('예상 소요 60h / 가용 시간 50h ⚠', true));
      expect(n[3].text, '상위 목표: 취업');
      expect(n[4].text, '기한이 아직 없어요');
      final ok = smartEvidence(hasTarget: false, hasDeadline: true, deadlineLabel: '12/31 (목)', estMinutes: 0, availableMinutes: null, parentGoal: ' ', formatMinutes: f);
      expect(ok[2].text, isNull);
      expect(ok[3].text, '상위 목표를 적으면 판단에 도움이 돼요');
      expect(ok[4].text, '✓ 기한 12/31 (목)');
    });
  });
}
