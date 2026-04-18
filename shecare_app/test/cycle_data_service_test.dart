// Unit tests for CycleDataService
//
// Run with:  flutter test test/cycle_data_service_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:shecare_app/features/tracking/cycle_data_service.dart';

void main() {
  // Helper: build CycleData with lastPeriodDate = N days ago
  CycleData dataWithLastPeriod(int daysAgo,
      {int cycleLength = 28, int periodDuration = 5}) {
    final last = DateTime.now().subtract(Duration(days: daysAgo));
    return CycleData(
      lastPeriodDate: DateTime(last.year, last.month, last.day),
      cycleLength: cycleLength,
      periodDuration: periodDuration,
    );
  }

  group('daysUntilNextPeriod', () {
    test('returns 21 when last period was 7 days ago (28-day cycle)', () {
      final data = dataWithLastPeriod(7);
      expect(CycleDataService.daysUntilNextPeriod(data), equals(21));
    });

    test('returns 0 when next period is today', () {
      final data = dataWithLastPeriod(28);
      expect(CycleDataService.daysUntilNextPeriod(data), equals(0));
    });

    test('returns negative when overdue', () {
      final data = dataWithLastPeriod(30); // 2 days overdue
      expect(CycleDataService.daysUntilNextPeriod(data), equals(-2));
    });

    test('handles custom cycle length of 35', () {
      final data = dataWithLastPeriod(10, cycleLength: 35);
      expect(CycleDataService.daysUntilNextPeriod(data), equals(25));
    });
  });

  group('isPeriodActive', () {
    test('true when last period was 2 days ago and duration is 5', () {
      final data = dataWithLastPeriod(2);
      expect(CycleDataService.isPeriodActive(data), isTrue);
    });

    test('true on first day of period (today)', () {
      final data = dataWithLastPeriod(0);
      expect(CycleDataService.isPeriodActive(data), isTrue);
    });

    test('true on last day of period', () {
      final data = dataWithLastPeriod(4); // day 5 of 5-day period
      expect(CycleDataService.isPeriodActive(data), isTrue);
    });

    test('false when period ended yesterday', () {
      final data = dataWithLastPeriod(5); // day 6, period is over
      expect(CycleDataService.isPeriodActive(data), isFalse);
    });

    test('false when next period has not started', () {
      final data = dataWithLastPeriod(10);
      expect(CycleDataService.isPeriodActive(data), isFalse);
    });
  });

  group('getCyclePhase', () {
    test('returns menstrual on day 1 (period start today)', () {
      final data = dataWithLastPeriod(0);
      expect(CycleDataService.getCyclePhase(data), CyclePhase.menstrual);
    });

    test('returns menstrual on day 5 (last period day)', () {
      final data = dataWithLastPeriod(4);
      expect(CycleDataService.getCyclePhase(data), CyclePhase.menstrual);
    });

    test('returns follicular on day 6', () {
      final data = dataWithLastPeriod(5);
      expect(CycleDataService.getCyclePhase(data), CyclePhase.follicular);
    });

    test('returns follicular on day 11', () {
      final data = dataWithLastPeriod(10);
      expect(CycleDataService.getCyclePhase(data), CyclePhase.follicular);
    });

    test('returns ovulation on day 12', () {
      final data = dataWithLastPeriod(11);
      expect(CycleDataService.getCyclePhase(data), CyclePhase.ovulation);
    });

    test('returns ovulation on day 16', () {
      final data = dataWithLastPeriod(15);
      expect(CycleDataService.getCyclePhase(data), CyclePhase.ovulation);
    });

    test('returns luteal on day 17', () {
      final data = dataWithLastPeriod(16);
      expect(CycleDataService.getCyclePhase(data), CyclePhase.luteal);
    });

    test('returns luteal on day 27 (day before next period)', () {
      final data = dataWithLastPeriod(26);
      expect(CycleDataService.getCyclePhase(data), CyclePhase.luteal);
    });
  });

  group('currentCycleDay', () {
    test('day 1 on first day of period', () {
      final data = dataWithLastPeriod(0);
      expect(CycleDataService.currentCycleDay(data), equals(1));
    });

    test('day 14 when 13 days have passed', () {
      final data = dataWithLastPeriod(13);
      expect(CycleDataService.currentCycleDay(data), equals(14));
    });

    test('clamps at cycleLength on overdue', () {
      final data = dataWithLastPeriod(40, cycleLength: 28);
      expect(CycleDataService.currentCycleDay(data), equals(28));
    });
  });

  group('getNextPeriodDate', () {
    test('next period is 28 days after last period', () {
      final last = DateTime(2026, 1, 1);
      final data = CycleData(lastPeriodDate: last, cycleLength: 28);
      final next = CycleDataService.getNextPeriodDate(data);
      expect(next, equals(DateTime(2026, 1, 29)));
    });

    test('respects custom cycle length of 30', () {
      final last = DateTime(2026, 3, 1);
      final data = CycleData(lastPeriodDate: last, cycleLength: 30);
      final next = CycleDataService.getNextPeriodDate(data);
      expect(next, equals(DateTime(2026, 3, 31)));
    });
  });

  group('getUpcomingPeriodDates', () {
    test('returns multiple upcoming dates', () {
      final data = dataWithLastPeriod(1, cycleLength: 28);
      final upcoming = CycleDataService.getUpcomingPeriodDates(data);
      expect(upcoming.length, greaterThan(0));
      // Each date should be ~28 days apart
      for (int i = 1; i < upcoming.length; i++) {
        final gap = upcoming[i].difference(upcoming[i - 1]).inDays;
        expect(gap, equals(28));
      }
    });
  });

  group('CyclePhaseExtension', () {
    test('all phases have a non-empty displayName', () {
      for (final phase in CyclePhase.values) {
        expect(phase.displayName, isNotEmpty);
        expect(phase.emoji, isNotEmpty);
        expect(phase.description, isNotEmpty);
        expect(phase.juniorTip, isNotEmpty);
      }
    });
  });
}
