class PortfolioModel {
  final String coinId;
  final String symbol;
  final double quantity;
  final double averageBuyPrice;
  final double currentPrice;

  const PortfolioModel({
    required this.coinId,
    required this.symbol,
    required this.quantity,
    required this.averageBuyPrice,
    required this.currentPrice,
  });

  double get totalInvestment {
    return quantity * averageBuyPrice;
  }

  double get currentValue {
    return quantity * currentPrice;
  }

  double get profitLoss {
    return currentValue - totalInvestment;
  }

  double get roiPercentage {
    if (totalInvestment == 0) {
      return 0;
    }

    return (profitLoss / totalInvestment) * 100;
  }

  factory PortfolioModel.fromJson(Map<String, dynamic> json) {
    return PortfolioModel(
      coinId: json['coinId']?.toString() ?? '',
      symbol: json['symbol']?.toString().toUpperCase() ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      averageBuyPrice:
          (json['averageBuyPrice'] as num?)?.toDouble() ?? 0,
      currentPrice: (json['currentPrice'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coinId': coinId,
      'symbol': symbol,
      'quantity': quantity,
      'averageBuyPrice': averageBuyPrice,
      'currentPrice': currentPrice,
    };
  }

  PortfolioModel copyWith({
    String? coinId,
    String? symbol,
    double? quantity,
    double? averageBuyPrice,
    double? currentPrice,
  }) {
    return PortfolioModel(
      coinId: coinId ?? this.coinId,
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      averageBuyPrice: averageBuyPrice ?? this.averageBuyPrice,
      currentPrice: currentPrice ?? this.currentPrice,
    );
  }
}