import 'dca_service.dart';
import 'decision_engine_service.dart';

class SipStrategyService {
  static Map<String, dynamic> monthlyPlan({
    required double monthlyInvestment,
    required double btcPrice,
    required double ethPrice,
    required double bnbPrice,
    required double cakePrice,
  }) {
    final allocation = DcaService.calculate(
      investment: monthlyInvestment,
      btcPrice: btcPrice,
      ethPrice: ethPrice,
      bnbPrice: bnbPrice,
      cakePrice: cakePrice,
    );

    return {
      "signal": DecisionEngineService.signal,
      "action": DecisionEngineService.action,
      "risk": DecisionEngineService.riskLevel,
      "confidence": DecisionEngineService.confidence,
      "allocation": allocation,
    };
  }

  static String yearlyAdvice(int month) {
    if (month <= 12) return "Build Position";
    if (month <= 24) return "Continue DCA";
    if (month <= 36) return "Accumulate";
    if (month <= 48) return "Review Portfolio";
    return "Prepare Profit Booking";
  }
}
