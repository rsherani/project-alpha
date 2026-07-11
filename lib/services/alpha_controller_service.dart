import '../screens/project_alpha_service.dart';
import 'market_service.dart';
import 'crypto_service.dart';
import 'ai_score_service.dart';

class AlphaControllerService {
  static Future<void> initialize() async {
    try {
      final coins = await CryptoService.getMarketData();

      double btc = 0;
      double eth = 0;
      double bnb = 0;
      double cake = 0;

      for (final coin in coins) {
        switch (coin.id) {
          case "bitcoin":
            btc = coin.currentPrice;
            break;
          case "ethereum":
            eth = coin.currentPrice;
            break;
          case "binancecoin":
            bnb = coin.currentPrice;
            break;
          case "pancakeswap-token":
            cake = coin.currentPrice;
            break;
        }
      }

      MarketService.updatePrices(
        btc: btc,
        eth: eth,
        bnb: bnb,
        cake: cake,
      );

      await AiScoreService.refresh();
    } catch (_) {}
  }

  static Map<String, dynamic> get dashboard =>
      ProjectAlphaService.dashboard();

  static String get signal =>
      ProjectAlphaService.finalSignal;

  static String get summary =>
      ProjectAlphaService.summary;

  static int get score =>
      ProjectAlphaService.score;
}
