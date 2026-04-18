import 'dart:convert';
import 'package:http/http.dart' as http;

// ============================================================
// ENUMS & MODELS
// ============================================================

enum PredictionPhase { menstrual, follicular, ovulation, luteal }

class MLPredictionResult {
  final DateTime nextPeriodDate;
  final int daysUntilPeriod;
  final PredictionPhase currentPhase;
  final int dayOfCycle;
  final int cluster;
  final FertileWindow fertileWindow;

  MLPredictionResult({
    required this.nextPeriodDate,
    required this.daysUntilPeriod,
    required this.currentPhase,
    required this.dayOfCycle,
    required this.cluster,
    required this.fertileWindow,
  });

  factory MLPredictionResult.fromJson(Map<String, dynamic> json) {
    return MLPredictionResult(
      nextPeriodDate: DateTime.parse(json['next_period_date'] as String),
      daysUntilPeriod: json['days_until_period'] as int,
      currentPhase: _parsePhase(json['current_phase'] as String),
      dayOfCycle: json['day_of_cycle'] as int,
      cluster: json['cluster'] as int,
      fertileWindow: FertileWindow.fromJson(
          json['fertile_window'] as Map<String, dynamic>),
    );
  }

  static PredictionPhase _parsePhase(String phaseName) {
    switch (phaseName.toLowerCase()) {
      case 'menstrual':
        return PredictionPhase.menstrual;
      case 'follicular':
        return PredictionPhase.follicular;
      case 'ovulation':
        return PredictionPhase.ovulation;
      case 'luteal':
        return PredictionPhase.luteal;
      default:
        return PredictionPhase.follicular;
    }
  }
}

class FertileWindow {
  final DateTime ovulationDate;
  final DateTime fertileStart;
  final DateTime fertileEnd;

  FertileWindow({
    required this.ovulationDate,
    required this.fertileStart,
    required this.fertileEnd,
  });

  factory FertileWindow.fromJson(Map<String, dynamic> json) {
    return FertileWindow(
      ovulationDate: DateTime.parse(json['ovulation_date'] as String),
      fertileStart: DateTime.parse(json['fertile_start'] as String),
      fertileEnd: DateTime.parse(json['fertile_end'] as String),
    );
  }
}

class MoodPredictionResult {
  final String moodLabel;
  final int moodLevel;
  final double confidencePct;
  final Map<String, double> probabilities;

  MoodPredictionResult({
    required this.moodLabel,
    required this.moodLevel,
    required this.confidencePct,
    required this.probabilities,
  });

  factory MoodPredictionResult.fromJson(Map<String, dynamic> json) {
    return MoodPredictionResult(
      moodLabel: json['mood_label'] as String,
      moodLevel: json['mood_level'] as int,
      confidencePct: (json['confidence_pct'] as num).toDouble(),
      probabilities: Map<String, double>.from(
        (json['probabilities'] as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
      ),
    );
  }
}

// ============================================================
// PREDICTION SERVICE
// ============================================================

/// Service to call the Python ML API for cycle predictions.
/// 
/// Configuration:
/// - Set `baseUrl` to your Python API endpoint (default: http://localhost:5000)
/// - Ensure the Python API is running and models are loaded
class MLCyclePredictionService {
  static const String defaultBaseUrl = 'http://localhost:5000';
  
  static String _baseUrl = defaultBaseUrl;

  static void setBaseUrl(String url) {
    _baseUrl = url;
  }

  // ----------------------------------------------------------
  // CYCLE PREDICTION
  // ----------------------------------------------------------

  /// Predict next period date and current cycle phase using ML model.
  ///
  /// Required parameters:
  /// - lastPeriodDate: ISO format string (YYYY-MM-DD)
  /// - age: user age
  /// - bmi: body mass index
  /// - stressLevel: 0-10 scale
  /// - sleepHours: hours slept per night
  /// - exerciseFrequency: 'Low', 'Moderate', 'High'
  /// - diet: 'Balanced', 'Vegetarian', 'Vegan', 'High-protein'
  /// - symptoms: comma-separated symptom list or single symptom
  ///
  /// Optional parameters improve accuracy:
  /// - avgCycleLength: average cycle in days (default: 28)
  /// - stdCycleLength: std dev of cycle (default: 2)
  /// - avgPeriodLength: average period duration (default: 5)
  /// - prevCycleLength: previous cycle length (default: 28)
  /// - todayDate: ISO format string for reference date (default: today)
  static Future<MLPredictionResult?> predictCycle({
    required String lastPeriodDate,
    required int age,
    required double bmi,
    required int stressLevel,
    required double sleepHours,
    required String exerciseFrequency,
    required String diet,
    required String symptoms,
    double? avgCycleLength,
    double? stdCycleLength,
    double? avgPeriodLength,
    double? prevCycleLength,
    String? todayDate,
  }) async {
    try {
      final payload = {
        'last_period_date': lastPeriodDate,
        'age': age,
        'bmi': bmi,
        'stress_level': stressLevel,
        'sleep_hours': sleepHours,
        'exercise_frequency': exerciseFrequency,
        'diet': diet,
        'symptoms': symptoms,
        if (avgCycleLength != null) 'avg_cycle_length': avgCycleLength,
        if (stdCycleLength != null) 'std_cycle_length': stdCycleLength,
        if (avgPeriodLength != null) 'avg_period_length': avgPeriodLength,
        if (prevCycleLength != null) 'prev_cycle_length': prevCycleLength,
        if (todayDate != null) 'today_date': todayDate,
      };

      final response = await http.post(
        Uri.parse('$_baseUrl/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Prediction API timeout'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        if (json['success'] == true) {
          return MLPredictionResult.fromJson(json);
        } else {
          throw Exception(json['error'] ?? 'Prediction failed');
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      print('Cycle prediction error: $e');
      rethrow;
    }
  }

  // ----------------------------------------------------------
  // MOOD PREDICTION  
  // ----------------------------------------------------------

  /// Predict mood based on cycle phase and health metrics.
  ///
  /// Core required parameters:
  /// - phase: Menstrual, Follicular, Ovulation, or Luteal
  /// - dayInStudy: day number in the cycle (1-based)
  /// - isWeekend: whether today is a weekend
  /// - overallScore: well-being score (0-100)
  /// - revitalizationScore: energy score (0-100)
  /// - deepSleepMinutes: minutes of deep sleep
  /// - restingHeartRate: resting heart rate (bpm)
  /// - restlessness: restlessness score (0-10)
  /// - wearableStressScore: device stress measurement (0-100)
  /// - nightlyTemperature: body temperature (°F or °C)
  ///
  /// Optional symptom parameters (improve accuracy):
  /// - fatigue, sleepIssue, foodCravings, headaches, cramps,
  ///   soreBreasts, appetite, exerciseLevel, indigestion, bloating
  ///   See API docs for valid values
  static Future<MoodPredictionResult?> predictMood({
    required String phase,
    required int dayInStudy,
    required bool isWeekend,
    required double overallScore,
    required double revitalizationScore,
    required double deepSleepMinutes,
    required double restingHeartRate,
    required double restlessness,
    required double wearableStressScore,
    required double nightlyTemperature,
    String? fatigue,
    String? sleepIssue,
    String? foodCravings,
    String? headaches,
    String? cramps,
    String? soreBreasts,
    String? appetite,
    String? exerciseLevel,
    String? indigestion,
    String? bloating,
    double? lh,
    double? estrogen,
    double? sleepPoints,
    double? responsivenessPoints,
    double? exertionPoints,
    double? baselineRelativeSampleStd,
  }) async {
    try {
      final payload = {
        'phase': phase,
        'day_in_study': dayInStudy,
        'is_weekend': isWeekend,
        'overall_score': overallScore,
        'revitalization_score': revitalizationScore,
        'deep_sleep_in_minutes': deepSleepMinutes,
        'resting_heart_rate': restingHeartRate,
        'restlessness': restlessness,
        'wearable_stress_score': wearableStressScore,
        'nightly_temperature': nightlyTemperature,
        if (fatigue != null) 'fatigue': fatigue,
        if (sleepIssue != null) 'sleepissue': sleepIssue,
        if (foodCravings != null) 'foodcravings': foodCravings,
        if (headaches != null) 'headaches': headaches,
        if (cramps != null) 'cramps': cramps,
        if (soreBreasts != null) 'sorebreasts': soreBreasts,
        if (appetite != null) 'appetite': appetite,
        if (exerciseLevel != null) 'exerciselevel': exerciseLevel,
        if (indigestion != null) 'indigestion': indigestion,
        if (bloating != null) 'bloating': bloating,
        if (lh != null) 'lh': lh,
        if (estrogen != null) 'estrogen': estrogen,
        if (sleepPoints != null) 'sleep_points': sleepPoints,
        if (responsivenessPoints != null) 'responsiveness_points': responsivenessPoints,
        if (exertionPoints != null) 'exertion_points': exertionPoints,
        if (baselineRelativeSampleStd != null)
          'baseline_relative_sample_std': baselineRelativeSampleStd,
      };

      final response = await http.post(
        Uri.parse('$_baseUrl/predict/mood'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Mood prediction API timeout'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        if (json['success'] == true) {
          return MoodPredictionResult.fromJson(json);
        } else {
          throw Exception(json['error'] ?? 'Mood prediction failed');
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      print('Mood prediction error: $e');
      rethrow;
    }
  }

  // ----------------------------------------------------------
  // HEALTH CHECK
  // ----------------------------------------------------------

  /// Check if the ML API is running and models are loaded.
  static Future<bool> isHealthy() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/health'),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
