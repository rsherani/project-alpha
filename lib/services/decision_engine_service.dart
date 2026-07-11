import 'ai_score_service.dart';
import 'market_analysis_service.dart';

class DecisionEngineService {
  static int get score => AiScoreService.score;

  static String get signal =>
      MarketAnalysisService.overallSignal;

  static String get action {
    if (score >= 80) return 'Continue SIP + Strong DCA';
    if (score >= 65) return 'Continue SIP + Buy on Dips';
    if (score >= 50) return 'Hold + Wait for Confirmation';
    if (score >= 35) return 'Reduce Risk + Keep USDT';
    return 'Avoid New Buying';
  }

  static String get confidence {
    if (score >= 80) return 'HIGH';
    if (score >= 60) return 'MEDIUM';
    return 'LOW';
  }

  static String get riskLevel {
    if (score >= 80) return 'LOW';
    if (score >= 65) return 'MODERATE';
    if (score >= 50) return 'MEDIUM';
    if (score >= 35) return 'HIGH';
    return 'EXTREME';
  }

  static List<String> get evidence {
    return [
      'Fear & Greed: ${AiScoreService.fearGreed}',
      'BTC Dominance: ${AiScoreService.btcDominance.toStringAsFixed(2)}%',
      'Altseason Score: ${AiScoreService.altSeason}',
      'AI Score: ${AiScoreService.score}/100',
    ];
  }

  static Map<String, dynamic> get report {
    return {
      'score': score,
      'signal': signal,
      'action': action,
      'confidence': confidence,
      'riskLevel': riskLevel,
      'evidence': evidence,
    };
  }
}