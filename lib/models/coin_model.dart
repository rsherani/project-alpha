class CoinModel {
  final String id;
  final String symbol;
  final String name;
  final String image;
  final double currentPrice;
  final double marketCap;
  final double totalVolume;
  final double priceChange24h;
  final double high24h;
  final double low24h;
  final String lastUpdated;

  const CoinModel({
    required this.id,
    required this.symbol,
    required this.name,
    required this.image,
    required this.currentPrice,
    required this.marketCap,
    required this.totalVolume,
    required this.priceChange24h,
    required this.high24h,
    required this.low24h,
    required this.lastUpdated,
  });

  String get trendArrow => priceChange24h >= 0 ? "↑" : "↓";

  String get signal {
    if (priceChange24h > 5) return "STRONG BUY";
    if (priceChange24h > 2) return "BUY";
    if (priceChange24h < -5) return "STRONG SELL";
    if (priceChange24h < -2) return "SELL";
    return "HOLD";
  }

  factory CoinModel.fromJson(Map<String, dynamic> json) {
    return CoinModel(
      id: json['id'] ?? '',
      symbol: json['symbol'] ?? '',
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      currentPrice: (json['currentPrice'] ?? 0).toDouble(),
      marketCap: (json['marketCap'] ?? 0).toDouble(),
      totalVolume: (json['totalVolume'] ?? 0).toDouble(),
      priceChange24h: (json['priceChange24h'] ?? 0).toDouble(),
      high24h: (json['high24h'] ?? 0).toDouble(),
      low24h: (json['low24h'] ?? 0).toDouble(),
      lastUpdated: json['lastUpdated'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'name': name,
      'image': image,
      'currentPrice': currentPrice,
      'marketCap': marketCap,
      'totalVolume': totalVolume,
      'priceChange24h': priceChange24h,
      'high24h': high24h,
      'low24h': low24h,
      'lastUpdated': lastUpdated,
    };
  }
}
