class MarketService {
  static String marketMood = "BULLISH";

  static String aiConclusion =
      "Continue SIP & DCA. Market structure remains strong.";

  static String smartMoney =
      "Institutions are accumulating Bitcoin.";

  static String bestOpportunity = "BTC";

  static String riskLevel = "LOW";

  static String bitcoinCycle = "ACCUMULATION";

  static double btcPrice = 0;
  static double ethPrice = 0;
  static double bnbPrice = 0;
  static double cakePrice = 0;

  static double fearGreed = 50;
  static double btcDominance = 55;
  static double altSeason = 45;

  static void updatePrices({
    required double btc,
    required double eth,
    required double bnb,
    required double cake,
  }) {
    btcPrice = btc;
    ethPrice = eth;
    bnbPrice = bnb;
    cakePrice = cake;
  }

  static void updateIndicators({
    required double fear,
    required double dominance,
    required double alt,
  }) {
    fearGreed = fear;
    btcDominance = dominance;
    altSeason = alt;
  }
}