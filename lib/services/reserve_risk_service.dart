class ReserveRiskService {
  const ReserveRiskService._();

  static Map<String, dynamic> report() {
    const double value = 0.0035;

    if (value <= 0.002) {
      return {
        'value': value,
        'marketPhase': 'HIGH OPPORTUNITY',
        'signal': 'STRONG BUY',
      };
    }

    if (value <= 0.008) {
      return {
        'value': value,
        'marketPhase': 'ACCUMULATION ZONE',
        'signal': 'BUY',
      };
    }

    if (value <= 0.020) {
      return {
        'value': value,
        'marketPhase': 'NEUTRAL ZONE',
        'signal': 'HOLD',
      };
    }

    return {
      'value': value,
      'marketPhase': 'HIGH RISK ZONE',
      'signal': 'REDUCE RISK',
    };
  }
}