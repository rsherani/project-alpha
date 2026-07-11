import 'ai_score_service.dart';

class RiskManagementService {
  static int get riskScore =>
      (100 - AiScoreService.score).clamp(0, 100).toInt();

  static String get level {
    if (riskScore <= 20) return "LOW";
    if (riskScore <= 40) return "MODERATE";
    if (riskScore <= 60) return "MEDIUM";
    if (riskScore <= 80) return "HIGH";
    return "EXTREME";
  }

  static String get recommendation {
    if (riskScore <= 20) return "Continue SIP";
    if (riskScore <= 40) return "Buy Carefully";
    if (riskScore <= 60) return "Hold Position";
    if (riskScore <= 80) return "Reduce Risk";
    return "Stay in USDT";
  }

  static String get message {
    if (riskScore <= 20) {
      return "Market risk is low based on the current AI score.";
    }

    if (riskScore <= 40) {
      return "Risk is manageable, but entries should stay disciplined.";
    }

    if (riskScore <= 60) {
      return "Risk is balanced. Avoid aggressive position sizing.";
    }

    if (riskScore <= 80) {
      return "Risk is elevated. Protect capital before adding exposure.";
    }

    return "Risk is extreme. New buying should wait for confirmation.";
  }

  static Map<String, dynamic> report() {
    return {
      "riskScore": riskScore,
      "level": level,
      "recommendation": recommendation,
      "message": message,
    };
  }
}
