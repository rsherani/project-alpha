class MarketService {
  static String marketMood = "BULLISH";

  static String aiConclusion =
      "Continue SIP & DCA. Market structure remains strong.";

  static String smartMoney = "Institutions are accumulating Bitcoin.";

  static String bestOpportunity = "BTC";

  static String riskLevel = "LOW";

  static String bitcoinCycle = "ACCUMULATION";

  static double btcPrice = 0;
  static double ethPrice = 0;
  static double bnbPrice = 0;
  static double cakePrice = 0;

  static double btcChange24h = 0;
  static double ethChange24h = 0;
  static double bnbChange24h = 0;
  static double cakeChange24h = 0;

  static DateTime? lastUpdated;

  static double fearGreed = 50;
  static double btcDominance = 55;
  static double altSeason = 45;

  static void updatePrices({
    required double btc,
    required double eth,
    required double bnb,
    required double cake,
    double? btcChange,
    double? ethChange,
    double? bnbChange,
    double? cakeChange,
    DateTime? updatedAt,
  }) {
    btcPrice = btc;
    ethPrice = eth;
    bnbPrice = bnb;
    cakePrice = cake;

    if (btcChange != null) btcChange24h = btcChange;
    if (ethChange != null) ethChange24h = ethChange;
    if (bnbChange != null) bnbChange24h = bnbChange;
    if (cakeChange != null) cakeChange24h = cakeChange;
    if (updatedAt != null) lastUpdated = updatedAt;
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
