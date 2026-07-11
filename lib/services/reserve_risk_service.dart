class ReserveRiskService {
  const ReserveRiskService._();

  static double _value = 0.0035;
  static const String dataStatus = "Estimated";
  static const String dataSource = "Project Alpha model";
  static const String note =
      "Estimated model value, not live Reserve Risk data.";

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
        'status': dataStatus,
        'source': dataSource,
        'note': note,
      };
    }

    if (_value <= 0.008) {
      return {
        'value': _value,
        'marketPhase': 'ACCUMULATION ZONE',
        'signal': 'BUY',
        'status': dataStatus,
        'source': dataSource,
        'note': note,
      };
    }

    if (_value <= 0.020) {
      return {
        'value': _value,
        'marketPhase': 'NEUTRAL ZONE',
        'signal': 'HOLD',
        'status': dataStatus,
        'source': dataSource,
        'note': note,
      };
    }

    return {
      'value': _value,
      'marketPhase': 'HIGH RISK ZONE',
      'signal': 'REDUCE RISK',
      'status': dataStatus,
      'source': dataSource,
      'note': note,
    };
  }
}
