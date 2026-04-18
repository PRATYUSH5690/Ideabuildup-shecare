import 'package:shecare_app/features/tracking/cycle_data_service.dart';
import 'package:shecare_app/features/tracking/ml_cycle_predictor.dart';

export 'cycle_data_service.dart';
export 'ml_cycle_predictor.dart';

// ============================================================
// HYBRID CYCLE SERVICE
// ============================================================

/// Integrates traditional cycle calculation with ML predictions.
/// Provides fallback behavior and gradual model warming.
class HybridCycleService {
  static const String defaultApiUrl = 'http://localhost:5000';

  /// Initialize the hybrid service with API configuration
  static void initialize({
    String mlApiUrl = defaultApiUrl,
  }) {
    MLCyclePredictionService.setBaseUrl(mlApiUrl);
  }

  // ----------------------------------------------------------
  // HYBRID PREDICTION (ML + Traditional Fallback)
  // ----------------------------------------------------------

  /// Get enriched cycle prediction combining ML and traditional calculations.
  /// 
  /// Strategy:
  /// 1. Try ML prediction first (more accurate with sufficient data)
  /// 2. Fall back to traditional calculation if ML fails
  /// 3. Blend results if both succeed for robustness
  static Future<EnrichedCyclePrediction> getPrediction({
    required CycleData cycleData,
    required UserHealthMetrics metrics,
    bool useMlPrimary = true,
  }) async {
    // Traditional calculation (always available)
    final traditional = TraditionalPrediction(
      nextPeriodDate: CycleDataService.getNextPeriodDate(cycleData),
      currentPhase: CycleDataService.getCyclePhase(cycleData),
      daysUntilPeriod: CycleDataService.daysUntilNextPeriod(cycleData),
      dayOfCycle: CycleDataService.currentCycleDay(cycleData),
    );

    // Try ML prediction
    try {
      final mlResult = await MLCyclePredictionService.predictCycle(
        lastPeriodDate: _formatDate(cycleData.lastPeriodDate),
        age: metrics.age,
        bmi: metrics.bmi,
        stressLevel: metrics.stressLevel,
        sleepHours: metrics.sleepHours,
        exerciseFrequency: metrics.exerciseFrequency,
        diet: metrics.diet,
        symptoms: metrics.symptoms,
        avgCycleLength: cycleData.cycleLength.toDouble(),
        avgPeriodLength: cycleData.periodDuration.toDouble(),
      );

      if (mlResult != null) {
        return EnrichedCyclePrediction(
          nextPeriodDate: mlResult.nextPeriodDate,
          currentPhase: _convertPhase(mlResult.currentPhase),
          daysUntilPeriod: mlResult.daysUntilPeriod,
          dayOfCycle: mlResult.dayOfCycle,
          fertileWindow: mlResult.fertileWindow,
          confidence: Confidence.high,
          source: PredictionSource.mlEnhanced,
          traditional: traditional,
        );
      }
    } catch (e) {
      print('ML prediction failed, using traditional: $e');
    }

    // Fallback to traditional
    return EnrichedCyclePrediction(
      nextPeriodDate: traditional.nextPeriodDate,
      currentPhase: traditional.currentPhase,
      daysUntilPeriod: traditional.daysUntilPeriod,
      dayOfCycle: traditional.dayOfCycle,
      fertileWindow: null,
      confidence: Confidence.medium,
      source: PredictionSource.traditional,
    );
  }

  // ----------------------------------------------------------
  // MOOD PREDICTION (ML-powered)
  // ----------------------------------------------------------

  /// Get mood prediction based on cycle phase and health metrics.
  /// Returns null if ML API is unavailable.
  static Future<MoodInsight?> getMoodInsight({
    required CycleData cycleData,
    required int dayInStudy,
    required bool isWeekend,
    required UserHealthMetrics metrics,
    MoodMetrics? moodMetrics,
  }) async {
    try {
      final phase = CycleDataService.getCyclePhase(cycleData);
      final phaseString = _phaseToString(phase);

      final result = await MLCyclePredictionService.predictMood(
        phase: phaseString,
        dayInStudy: dayInStudy,
        isWeekend: isWeekend,
        overallScore: moodMetrics?.overallScore ?? 50,
        revitalizationScore: moodMetrics?.revitalizationScore ?? 50,
        deepSleepMinutes: moodMetrics?.deepSleepMinutes ?? 300,
        restingHeartRate: moodMetrics?.restingHeartRate ?? 65,
        restlessness: moodMetrics?.restlessness ?? 5,
        wearableStressScore: moodMetrics?.wearableStressScore ?? 50,
        nightlyTemperature: moodMetrics?.nightlyTemperature ?? 98.6,
        fatigue: moodMetrics?.fatigue,
        sleepIssue: moodMetrics?.sleepIssue,
        cramps: moodMetrics?.cramps,
      );

      if (result == null) return null;

      return MoodInsight(
        prediction: result,
        cyclePhase: phase,
      );
    } catch (e) {
      print('Mood prediction unavailable: $e');
      return null;
    }
  }

  // ----------------------------------------------------------
  // PERIODIC RETRAINING (Call periodically to improve model)
  // ----------------------------------------------------------

  /// Update the model with new cycle data when user logs a period.
  /// In production, this would send data to a retraining pipeline.
  static Future<void> onPeriodLogged({
    required CycleData newCycleData,
    required UserHealthMetrics metrics,
  }) async {
    // TODO: Implement batch data collection and periodic model retraining
    // This could be implemented with a separate endpoint /train or /log-data
    print('Period logged - in production, this would feed the model');
  }

  // ----------------------------------------------------------
  // HELPERS
  // ----------------------------------------------------------

  static String _formatDate(DateTime dt) {
    return dt.toIso8601String().split('T')[0];
  }

  static CyclePhase _convertPhase(PredictionPhase phase) {
    switch (phase) {
      case PredictionPhase.menstrual:
        return CyclePhase.menstrual;
      case PredictionPhase.follicular:
        return CyclePhase.follicular;
      case PredictionPhase.ovulation:
        return CyclePhase.ovulation;
      case PredictionPhase.luteal:
        return CyclePhase.luteal;
    }
  }

  static String _phaseToString(CyclePhase phase) {
    switch (phase) {
      case CyclePhase.menstrual:
        return 'Menstrual';
      case CyclePhase.follicular:
        return 'Follicular';
      case CyclePhase.ovulation:
        return 'Ovulation';
      case CyclePhase.luteal:
        return 'Luteal';
    }
  }
}

// ============================================================
// DATA MODELS
// ============================================================

/// User health metrics for ML input
class UserHealthMetrics {
  final int age;
  final double bmi;
  final int stressLevel; // 0-10
  final double sleepHours;
  final String exerciseFrequency; // Low, Moderate, High
  final String diet; // Balanced, Vegetarian, Vegan, High-protein
  final String symptoms; // comma-separated or single

  UserHealthMetrics({
    required this.age,
    required this.bmi,
    required this.stressLevel,
    required this.sleepHours,
    required this.exerciseFrequency,
    required this.diet,
    required this.symptoms,
  });
}

/// Detailed mood metrics for mood prediction
class MoodMetrics {
  final double overallScore; // 0-100
  final double revitalizationScore; // 0-100
  final double deepSleepMinutes;
  final double restingHeartRate;
  final double restlessness; // 0-10
  final double wearableStressScore; // 0-100
  final double nightlyTemperature;
  final String? fatigue;
  final String? sleepIssue;
  final String? cramps;
  final String? headaches;
  final String? bloating;

  MoodMetrics({
    required this.overallScore,
    required this.revitalizationScore,
    required this.deepSleepMinutes,
    required this.restingHeartRate,
    required this.restlessness,
    required this.wearableStressScore,
    required this.nightlyTemperature,
    this.fatigue,
    this.sleepIssue,
    this.cramps,
    this.headaches,
    this.bloating,
  });
}

/// Enriched prediction combining ML and traditional approaches
class EnrichedCyclePrediction {
  final DateTime nextPeriodDate;
  final CyclePhase currentPhase;
  final int daysUntilPeriod;
  final int dayOfCycle;
  final FertileWindow? fertileWindow;
  final Confidence confidence;
  final PredictionSource source;
  final TraditionalPrediction? traditional;

  EnrichedCyclePrediction({
    required this.nextPeriodDate,
    required this.currentPhase,
    required this.daysUntilPeriod,
    required this.dayOfCycle,
    this.fertileWindow,
    required this.confidence,
    required this.source,
    this.traditional,
  });
}

/// Traditional calculation baseline
class TraditionalPrediction {
  final DateTime nextPeriodDate;
  final CyclePhase currentPhase;
  final int daysUntilPeriod;
  final int dayOfCycle;

  TraditionalPrediction({
    required this.nextPeriodDate,
    required this.currentPhase,
    required this.daysUntilPeriod,
    required this.dayOfCycle,
  });
}

/// Mood insight with confidence and phase context
class MoodInsight {
  final MoodPredictionResult prediction;
  final CyclePhase cyclePhase;

  MoodInsight({
    required this.prediction,
    required this.cyclePhase,
  });
}

enum Confidence { low, medium, high }

enum PredictionSource {
  mlEnhanced,
  mlFallback,
  traditional,
}
