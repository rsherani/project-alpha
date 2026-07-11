class ReserveRiskService {
  const ReserveRiskService._();

  static double _value = 0.0035;

  static double get value => _value;

  static void update(double newValue) {
    _value = newValue;
  }

  static Map<String, dynamic> report() {
    if (_value <= 0.002) {
      return {
        'value': _value,
        'marketPhase': 'HIGH OPPORTUNITY',
        'signal': 'STRONG BUY',
      };
    }

    if (_value <= 0.008) {
      return {
        'value': _value,
        'marketPhase': 'ACCUMULATION ZONE',
        'signal': 'BUY',
      };
    }

    if (_value <= 0.020) {
      return {
        'value': _value,
        'marketPhase': 'NEUTRAL ZONE',
        'signal': 'HOLD',
      };
    }

    return {
      'value': _value,
      'marketPhase': 'HIGH RISK ZONE',
      'signal': 'REDUCE RISK',
    };
  }
}
