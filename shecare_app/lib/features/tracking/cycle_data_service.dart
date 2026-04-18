import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// ============================================================
// ENUMS
// ============================================================

/// The four phases of a menstrual cycle
enum CyclePhase { menstrual, follicular, ovulation, luteal }

extension CyclePhaseExtension on CyclePhase {
  String get displayName {
    switch (this) {
      case CyclePhase.menstrual:
        return 'Menstrual Phase';
      case CyclePhase.follicular:
        return 'Follicular Phase';
      case CyclePhase.ovulation:
        return 'Ovulation Phase';
      case CyclePhase.luteal:
        return 'Luteal Phase';
    }
  }

  String get emoji {
    switch (this) {
      case CyclePhase.menstrual:
        return '🩸';
      case CyclePhase.follicular:
        return '🌱';
      case CyclePhase.ovulation:
        return '🌸';
      case CyclePhase.luteal:
        return '🌕';
    }
  }

  String get description {
    switch (this) {
      case CyclePhase.menstrual:
        return 'Your period is here. Rest, stay hydrated, and use a heating pad for cramps.';
      case CyclePhase.follicular:
        return 'Energy is rising! Great time for exercise and new challenges.';
      case CyclePhase.ovulation:
        return 'You\'re in your fertile window. You may feel more confident and social today.';
      case CyclePhase.luteal:
        return 'Wind-down phase. Prioritize sleep and healthy meals to ease PMS.';
    }
  }

  /// Junior-mode friendly tip
  String get juniorTip {
    switch (this) {
      case CyclePhase.menstrual:
        return 'Your period is here. Keep a pad/tampon in your bag just in case!';
      case CyclePhase.follicular:
        return 'You might feel more energetic this week — great time for sports!';
      case CyclePhase.ovulation:
        return 'Mid-cycle — you\'re at your social best. Enjoy time with friends!';
      case CyclePhase.luteal:
        return 'Your period is coming. It\'s normal to feel a little moody or tired.';
    }
  }
}

// ============================================================
// DATA MODEL
// ============================================================

class CycleData {
  /// The date the last period STARTED
  final DateTime lastPeriodDate;

  /// Average cycle length in days (default 28)
  final int cycleLength;

  /// How many days the period lasts (default 5)
  final int periodDuration;

  /// Historical record of past period start dates (newest first)
  final List<DateTime> history;

  const CycleData({
    required this.lastPeriodDate,
    this.cycleLength = 28,
    this.periodDuration = 5,
    this.history = const [],
  });

  CycleData copyWith({
    DateTime? lastPeriodDate,
    int? cycleLength,
    int? periodDuration,
    List<DateTime>? history,
  }) {
    return CycleData(
      lastPeriodDate: lastPeriodDate ?? this.lastPeriodDate,
      cycleLength: cycleLength ?? this.cycleLength,
      periodDuration: periodDuration ?? this.periodDuration,
      history: history ?? this.history,
    );
  }

  // ---- JSON Serialization ----

  Map<String, dynamic> toJson() => {
        'lastPeriodDate': lastPeriodDate.toIso8601String(),
        'cycleLength': cycleLength,
        'periodDuration': periodDuration,
        'history': history.map((d) => d.toIso8601String()).toList(),
      };

  factory CycleData.fromJson(Map<String, dynamic> json) {
    return CycleData(
      lastPeriodDate: DateTime.parse(json['lastPeriodDate'] as String),
      cycleLength: (json['cycleLength'] as num?)?.toInt() ?? 28,
      periodDuration: (json['periodDuration'] as num?)?.toInt() ?? 5,
      history: ((json['history'] as List<dynamic>?) ?? [])
          .map((e) => DateTime.parse(e as String))
          .toList(),
    );
  }
}

// ============================================================
// SERVICE — Persistence & Calculations
// ============================================================

class CycleDataService {
  static const _prefKey = 'cycle_data_v1';

  // ----------------------------------------------------------
  // PERSISTENCE
  // ----------------------------------------------------------

  /// Save cycle data to SharedPreferences
  static Future<void> save(CycleData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, jsonEncode(data.toJson()));
  }

  /// Load cycle data from SharedPreferences.
  /// Returns null if the user has never logged a period.
  static Future<CycleData?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefKey);
    if (raw == null) return null;
    try {
      return CycleData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null; // Corrupted data — treat as unset
    }
  }

  /// Log a new period start date.
  /// Adds the old lastPeriodDate to history and recalculates average cycle length.
  static Future<CycleData> logNewPeriod({
    required DateTime periodStartDate,
    int? cycleLengthOverride,
    int? periodDurationOverride,
  }) async {
    final existing = await load();

    List<DateTime> newHistory = [];
    int newCycleLength = cycleLengthOverride ?? 28;
    int newPeriodDuration = periodDurationOverride ?? 5;

    if (existing != null) {
      // Push old lastPeriodDate into history
      newHistory = [existing.lastPeriodDate, ...existing.history];
      // Keep max 12 past entries (a year's worth)
      if (newHistory.length > 12) newHistory = newHistory.sublist(0, 12);

      // Recalculate average cycle length from history if not overridden
      if (cycleLengthOverride == null && newHistory.isNotEmpty) {
        newCycleLength = _calculateAverageCycleLength(
          periodStartDate,
          newHistory,
        );
      } else {
        newCycleLength = cycleLengthOverride ?? existing.cycleLength;
      }

      newPeriodDuration = periodDurationOverride ?? existing.periodDuration;
    }

    final updated = CycleData(
      lastPeriodDate: _normalizeDate(periodStartDate),
      cycleLength: newCycleLength,
      periodDuration: newPeriodDuration,
      history: newHistory,
    );
    await save(updated);
    return updated;
  }

  // ----------------------------------------------------------
  // CALCULATIONS
  // ----------------------------------------------------------

  /// Normalize a DateTime to midnight (strip time component)
  static DateTime _normalizeDate(DateTime dt) =>
      DateTime(dt.year, dt.month, dt.day);

  static DateTime today() => _normalizeDate(DateTime.now());

  /// Returns the predicted start date of the next period
  static DateTime getNextPeriodDate(CycleData data) {
    return _normalizeDate(data.lastPeriodDate)
        .add(Duration(days: data.cycleLength));
  }

  /// Returns how many days until the next period.
  /// - Positive → days remaining
  /// - 0         → period is today
  /// - Negative  → overdue (period hasn't been logged)
  static int daysUntilNextPeriod(CycleData data) {
    final nextDate = getNextPeriodDate(data);
    return nextDate.difference(today()).inDays;
  }

  /// Returns true if today falls within the active period window
  static bool isPeriodActive(CycleData data) {
    final start = _normalizeDate(data.lastPeriodDate);
    final end = start.add(Duration(days: data.periodDuration - 1));
    final t = today();
    return !t.isBefore(start) && !t.isAfter(end);
  }

  /// Returns the current cycle phase based on how many days since last period
  static CyclePhase getCyclePhase(CycleData data) {
    final start = _normalizeDate(data.lastPeriodDate);
    final dayOfCycle = today().difference(start).inDays + 1; // 1-indexed

    // Cap at cycle length so we don't run past the cycle
    final d = dayOfCycle.clamp(1, data.cycleLength);

    if (d <= data.periodDuration) {
      return CyclePhase.menstrual;
    } else if (d <= 11) {
      return CyclePhase.follicular;
    } else if (d <= 16) {
      return CyclePhase.ovulation;
    } else {
      return CyclePhase.luteal;
    }
  }

  /// Day number within the current cycle (1 = first day of period)
  static int currentCycleDay(CycleData data) {
    final start = _normalizeDate(data.lastPeriodDate);
    final d = today().difference(start).inDays + 1;
    return d.clamp(1, data.cycleLength);
  }

  /// Predicted period dates for the next [months] months, used to highlight
  /// the calendar. Returns a list of period-start DateTimes.
  static List<DateTime> getUpcomingPeriodDates(CycleData data,
      {int months = 3}) {
    final List<DateTime> dates = [];
    DateTime next = getNextPeriodDate(data);
    final limit = today().add(Duration(days: months * 31));
    while (next.isBefore(limit)) {
      dates.add(next);
      next = next.add(Duration(days: data.cycleLength));
    }
    return dates;
  }

  /// Returns dates that fall within a period window (bleed days)
  /// for the given [month] to highlight the calendar strip.
  static Set<DateTime> getPeriodDaysInMonth(CycleData data, DateTime month) {
    final Set<DateTime> periodDays = {};

    // Go back a few cycles to ensure we catch periods that started last month
    // but bleed into the current month
    DateTime cursor = _normalizeDate(data.lastPeriodDate);
    final monthStart = DateTime(month.year, month.month, 1);
    final monthEnd = DateTime(month.year, month.month + 1, 0); // last day

    // Walk backwards from lastPeriodDate by up to 6 cycles
    for (int i = 0; i < 6; i++) {
      final start = cursor.subtract(Duration(days: data.cycleLength * i));
      for (int d = 0; d < data.periodDuration; d++) {
        final day = start.add(Duration(days: d));
        if (!day.isBefore(monthStart) && !day.isAfter(monthEnd)) {
          periodDays.add(day);
        }
      }
    }

    // Walk forward: current cycle + upcoming cycles
    cursor = _normalizeDate(data.lastPeriodDate);
    for (int i = 0; i < 6; i++) {
      final start = cursor.add(Duration(days: data.cycleLength * i));
      for (int d = 0; d < data.periodDuration; d++) {
        final day = start.add(Duration(days: d));
        if (!day.isBefore(monthStart) && !day.isAfter(monthEnd)) {
          periodDays.add(day);
        }
      }
    }

    return periodDays;
  }

  // ----------------------------------------------------------
  // PRIVATE HELPERS
  // ----------------------------------------------------------

  /// Calculate average cycle length from a list of start dates (newest first)
  static int _calculateAverageCycleLength(
    DateTime latestDate,
    List<DateTime> history,
  ) {
    if (history.isEmpty) return 28;

    final allDates = [_normalizeDate(latestDate), ...history];
    final List<int> gaps = [];
    for (int i = 0; i < allDates.length - 1; i++) {
      final gap = allDates[i].difference(allDates[i + 1]).inDays;
      if (gap > 15 && gap < 60) {
        // Sanity filter: ignore gaps outside realistic range
        gaps.add(gap);
      }
    }

    if (gaps.isEmpty) return 28;
    final avg = gaps.reduce((a, b) => a + b) ~/ gaps.length;
    return avg.clamp(21, 35); // Clamp to medically normal range
  }
}
