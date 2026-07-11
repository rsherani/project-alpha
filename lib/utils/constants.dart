class AppConstants {
  AppConstants._();

  static const String appName = "Project Alpha";
  static const String version = "1.0.0";

  static const String coingeckoApi =
      "https://api.coingecko.com/api/v3";

  static const String cryptoNewsApi =
      "https://min-api.cryptocompare.com/data/v2/news/?lang=EN";

  static const String fearGreedApi =
      "https://api.alternative.me/fng/";

  static const String globalMarketApi =
      "https://api.coingecko.com/api/v3/global";

  static const List<String> supportedCoins = [
    "bitcoin",
    "ethereum",
    "binancecoin",
    "pancakeswap-token",
  ];

  static const List<String> watchlist = [
    "BTC",
    "ETH",
    "BNB",
    "CAKE",
  ];

  static const double btcAllocation = 50.0;
  static const double ethAllocation = 30.0;
  static const double bnbAllocation = 10.0;
  static const double cakeAllocation = 10.0;
}