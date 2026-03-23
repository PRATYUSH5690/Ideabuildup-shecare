# api.py — Combined Prediction REST API
# Run:      python api.py
# Endpoints:
#   POST http://localhost:5000/predict            ← cycle prediction
#   POST http://localhost:5000/predict/mood       ← mood prediction
#   POST http://localhost:5000/predict/symptoms   ← symptom prediction
#   GET  http://localhost:5000/health             ← health check
#
# Required files in saved_models/:
#   cycle:    kmeans_model.pkl, scaler_cluster.pkl,
#             rf_regressor.pkl, rf_classifier.pkl, feature_config.json
#   mood:     mood_model.pkl, mood_config.json
#   symptoms: symptom_model.pkl, symptom_encoders.pkl, feature_encoders.pkl

from flask import Flask, request, jsonify
from datetime import datetime, timedelta
import joblib, json, pandas as pd

app = Flask(__name__)

# ── 1. Load all models ─────────────────────────────────────────────────────────
# Cycle models
kmeans         = joblib.load('saved_models/kmeans_model.pkl')
scaler_cluster = joblib.load('saved_models/scaler_cluster.pkl')
rf_regressor   = joblib.load('saved_models/rf_regressor.pkl')
rf_classifier  = joblib.load('saved_models/rf_classifier.pkl')

# Mood model
mood_model = joblib.load('saved_models/mood_model.pkl')

# Symptom model
symptom_model    = joblib.load('saved_models/symptom_model.pkl')
symptom_encoders = joblib.load('saved_models/symptom_encoders.pkl')  # target encoders
feature_encoders = joblib.load('saved_models/feature_encoders.pkl')  # input encoders

# ── 2. Load configs ────────────────────────────────────────────────────────────
with open('saved_models/feature_config.json') as f:
    cfg = json.load(f)

with open('saved_models/mood_config.json') as f:
    mood_cfg = json.load(f)

# ── 3. Unpack cycle config ─────────────────────────────────────────────────────
REG_FEATURES = cfg['regressor_features']
CLS_FEATURES = cfg['classifier_features']
PHASE_NAMES  = {int(k): v for k, v in cfg['phase_names'].items()}
EX_MAP       = cfg['exercise_map']
DIET_MAP     = cfg['diet_map']
SYM_MAP      = cfg['symptom_map']

# ── 4. Unpack mood config ──────────────────────────────────────────────────────
MOOD_FEATURES = mood_cfg['mood_features']
MOOD_NAMES    = {int(k): v for k, v in mood_cfg['mood_names'].items()}
ORDINAL_MAP   = mood_cfg['ordinal_map']
PHASE_MAP     = mood_cfg['phase_map']

# ── 5. Symptom model constants ─────────────────────────────────────────────────
SYMPTOM_TARGETS  = ['headaches', 'cramps', 'sorebreasts', 'fatigue',
                    'foodcravings', 'indigestion', 'bloating']
SYMPTOM_FEATURES = ['phase', 'estrogen', 'pdg', 'stress', 'sleepissue',
                    'appetite', 'exerciselevel', 'day_in_study', 'is_weekend']

# ── 6. Helper functions ────────────────────────────────────────────────────────
def fertile_window(next_period):
    ovulation = next_period - timedelta(days=14)
    return {
        'ovulation_date': ovulation.strftime('%Y-%m-%d'),
        'fertile_start' : (ovulation - timedelta(days=2)).strftime('%Y-%m-%d'),
        'fertile_end'   : (ovulation + timedelta(days=2)).strftime('%Y-%m-%d'),
    }

# ── 7. Cycle prediction endpoint ───────────────────────────────────────────────
@app.route('/predict', methods=['POST'])
def predict():
    """
    POST /predict
    Required: last_period_date, age, bmi, stress_level, sleep_hours,
              exercise_frequency, diet, symptoms
    Optional: avg_cycle_length, std_cycle_length, avg_period_length,
              prev_cycle_length, today_date
    """
    try:
        data = request.get_json(force=True)

        last_start = datetime.strptime(data['last_period_date'], '%Y-%m-%d')
        age        = int(data['age'])
        bmi        = float(data['bmi'])
        stress     = int(data['stress_level'])
        sleep      = float(data['sleep_hours'])
        exercise   = data['exercise_frequency']
        diet       = data['diet']
        symptoms   = data['symptoms']

        avg_cycle  = float(data.get('avg_cycle_length',  cfg['global_avg_cycle']))
        std_cycle  = float(data.get('std_cycle_length',  cfg['global_std_cycle']))
        avg_period = float(data.get('avg_period_length', cfg['global_avg_period']))
        prev_cycle = float(data.get('prev_cycle_length', avg_cycle))
        today_str  = data.get('today_date')
        today      = datetime.strptime(today_str, '%Y-%m-%d') if today_str \
                     else datetime.today().replace(hour=0, minute=0, second=0, microsecond=0)

        ex_enc = EX_MAP.get(exercise, 1)
        di_enc = DIET_MAP.get(diet, 3)
        sy_enc = SYM_MAP.get(symptoms, 1)

        cluster_input = scaler_cluster.transform(
            [[avg_cycle, std_cycle, bmi, stress, sleep]]
        )
        cluster = int(kmeans.predict(cluster_input)[0])

        row = pd.DataFrame([{
            'Age': age, 'BMI': bmi, 'Stress Level': stress, 'Sleep Hours': sleep,
            'exercise_enc': ex_enc, 'diet_enc': di_enc, 'symptom_enc': sy_enc,
            'user_avg_cycle': avg_cycle, 'user_std_cycle': std_cycle,
            'user_avg_period': avg_period, 'prev_cycle_length': prev_cycle,
            'cluster_label': cluster,
        }])

        days_ahead       = int(round(rf_regressor.predict(row[REG_FEATURES])[0]))
        next_period_date = last_start + timedelta(days=days_ahead)

        day_of_cycle = max(1, (today - last_start).days + 1)
        row['Period Length'] = avg_period
        phase = int(rf_classifier.predict(row[CLS_FEATURES])[0])

        if day_of_cycle <= round(avg_period):
            phase = 0
        elif 13 <= day_of_cycle <= 15:
            phase = 2

        fw = fertile_window(next_period_date)

        return jsonify({
            'success'           : True,
            'next_period_date'  : next_period_date.strftime('%Y-%m-%d'),
            'days_until_period' : (next_period_date - today).days,
            'current_phase'     : PHASE_NAMES[phase],
            'day_of_cycle'      : day_of_cycle,
            'cluster'           : cluster,
            'fertile_window'    : fw,
        })

    except KeyError as e:
        return jsonify({'success': False, 'error': f'Missing field: {str(e)}'}), 400
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500


# ── 8. Mood prediction endpoint ────────────────────────────────────────────────
@app.route('/predict/mood', methods=['POST'])
def predict_mood():
    """
    POST /predict/mood
    Required: phase, day_in_study, is_weekend, overall_score,
              revitalization_score, deep_sleep_in_minutes,
              resting_heart_rate, restlessness,
              wearable_stress_score, nightly_temperature
    Optional: fatigue, sleepissue, foodcravings, headaches, cramps,
              sorebreasts, appetite, exerciselevel, indigestion, bloating,
              lh, estrogen, sleep_points, responsiveness_points,
              exertion_points, baseline_relative_sample_std
    """
    try:
        data = request.get_json(force=True)

        phase                 = data['phase']
        day_in_study          = int(data['day_in_study'])
        is_weekend            = bool(data['is_weekend'])
        overall_score         = float(data['overall_score'])
        revitalization_score  = float(data['revitalization_score'])
        deep_sleep_in_minutes = float(data['deep_sleep_in_minutes'])
        resting_heart_rate    = float(data['resting_heart_rate'])
        restlessness          = float(data['restlessness'])
        wearable_stress_score = float(data['wearable_stress_score'])
        nightly_temperature   = float(data['nightly_temperature'])

        fatigue       = data.get('fatigue',       'Low')
        sleepissue    = data.get('sleepissue',    'Low')
        foodcravings  = data.get('foodcravings',  'Low')
        headaches     = data.get('headaches',     'Not at all')
        cramps        = data.get('cramps',        'Not at all')
        sorebreasts   = data.get('sorebreasts',   'Not at all')
        appetite      = data.get('appetite',      'Moderate')
        exerciselevel = data.get('exerciselevel', 'Moderate')
        indigestion   = data.get('indigestion',   'Not at all')
        bloating      = data.get('bloating',      'Not at all')

        lh                           = float(data.get('lh',                           -1))
        estrogen                     = float(data.get('estrogen',                     -1))
        sleep_points                 = float(data.get('sleep_points',                 -1))
        responsiveness_points        = float(data.get('responsiveness_points',        -1))
        exertion_points              = float(data.get('exertion_points',              -1))
        baseline_relative_sample_std = float(data.get('baseline_relative_sample_std', -1))

        row = pd.DataFrame([{
            'phase_enc'                    : PHASE_MAP.get(phase, -1),
            'is_weekend_enc'               : int(is_weekend),
            'day_in_study'                 : day_in_study,
            'lh'                           : lh,
            'estrogen'                     : estrogen,
            'overall_score'                : overall_score,
            'revitalization_score'         : revitalization_score,
            'deep_sleep_in_minutes'        : deep_sleep_in_minutes,
            'resting_heart_rate'           : resting_heart_rate,
            'restlessness'                 : restlessness,
            'wearable_stress_score'        : wearable_stress_score,
            'sleep_points'                 : sleep_points,
            'responsiveness_points'        : responsiveness_points,
            'exertion_points'              : exertion_points,
            'nightly_temperature'          : nightly_temperature,
            'baseline_relative_sample_std' : baseline_relative_sample_std,
            'fatigue_enc'                  : ORDINAL_MAP.get(fatigue,       -1),
            'sleepissue_enc'               : ORDINAL_MAP.get(sleepissue,    -1),
            'foodcravings_enc'             : ORDINAL_MAP.get(foodcravings,  -1),
            'headaches_enc'                : ORDINAL_MAP.get(headaches,     -1),
            'cramps_enc'                   : ORDINAL_MAP.get(cramps,        -1),
            'sorebreasts_enc'              : ORDINAL_MAP.get(sorebreasts,   -1),
            'appetite_enc'                 : ORDINAL_MAP.get(appetite,      -1),
            'exerciselevel_enc'            : ORDINAL_MAP.get(exerciselevel, -1),
            'indigestion_enc'              : ORDINAL_MAP.get(indigestion,   -1),
            'bloating_enc'                 : ORDINAL_MAP.get(bloating,      -1),
        }])

        pred       = int(mood_model.predict(row[MOOD_FEATURES])[0])
        proba      = mood_model.predict_proba(row[MOOD_FEATURES])[0]
        confidence = round(float(max(proba)) * 100, 1)

        return jsonify({
            'success'       : True,
            'mood_label'    : MOOD_NAMES[pred],
            'mood_level'    : pred,
            'confidence_pct': confidence,
            'probabilities' : {
                MOOD_NAMES[i]: round(float(p) * 100, 1)
                for i, p in enumerate(proba)
            }
        })

    except KeyError as e:
        return jsonify({'success': False, 'error': f'Missing field: {str(e)}'}), 400
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500


# ── 9. Symptom prediction endpoint ────────────────────────────────────────────
@app.route('/predict/symptoms', methods=['POST'])
def predict_symptoms():
    """
    POST /predict/symptoms
    Required: phase, day_in_study, is_weekend, stress,
              sleepissue, appetite, exerciselevel
    Optional: estrogen, pdg (hormones — use -1 if not available)

    Returns predicted severity for:
      headaches, cramps, sorebreasts, fatigue,
      foodcravings, indigestion, bloating
    """
    try:
        data = request.get_json(force=True)

        # --- Build raw input row (strings, not yet encoded) ---
        raw_row = {
            'phase'        : data['phase'],
            'estrogen'     : float(data.get('estrogen', -1)),
            'pdg'          : float(data.get('pdg',      -1)),
            'stress'       : data['stress'],
            'sleepissue'   : data['sleepissue'],
            'appetite'     : data['appetite'],
            'exerciselevel': data['exerciselevel'],
            'day_in_study' : int(data['day_in_study']),
            'is_weekend'   : int(bool(data['is_weekend'])),
        }

        row = pd.DataFrame([raw_row])

        # --- Encode input features using saved feature_encoders ---
        for col in row.columns:
            if col in feature_encoders:
                row[col] = feature_encoders[col].transform(row[col])

        # --- Predict all 7 symptoms at once ---
        predictions = symptom_model.predict(row[SYMPTOM_FEATURES])[0]

        # --- Decode predictions back to original labels ---
        result = {}
        for i, symptom in enumerate(SYMPTOM_TARGETS):
            encoder = symptom_encoders[symptom]
            decoded = encoder.inverse_transform([predictions[i]])[0]
            result[symptom] = str(decoded)

        return jsonify({
            'success' : True,
            'symptoms': result,
        })

    except KeyError as e:
        return jsonify({'success': False, 'error': f'Missing field: {str(e)}'}), 400
    except Exception as e:
        return jsonify({'success': False, 'error': str(e)}), 500


# ── 10. Health check ───────────────────────────────────────────────────────────
@app.route('/health', methods=['GET'])
def health():
    return jsonify({
        'status'       : 'ok',
        'models_loaded': {
            'cycle'   : True,
            'mood'    : True,
            'symptoms': True,
        }
    })


# ── 11. Run server — always last ───────────────────────────────────────────────
if __name__ == '__main__':
    app.run(debug=True, port=5000)