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
      averageBuyPrice: (json['averageBuyPrice'] as num?)?.toDouble() ?? 0,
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

class DcaCoinEntry {
  final String coinId;
  final String symbol;
  final double allocationPercent;
  final double allocatedUsdt;
  final double priceSnapshot;
  final double quantity;

  const DcaCoinEntry({
    required this.coinId,
    required this.symbol,
    required this.allocationPercent,
    required this.allocatedUsdt,
    required this.priceSnapshot,
    required this.quantity,
  });

  factory DcaCoinEntry.fromJson(Map<String, dynamic> json) {
    return DcaCoinEntry(
      coinId: json['coinId']?.toString() ?? '',
      symbol: json['symbol']?.toString().toUpperCase() ?? '',
      allocationPercent: (json['allocationPercent'] as num?)?.toDouble() ?? 0,
      allocatedUsdt: (json['allocatedUsdt'] as num?)?.toDouble() ?? 0,
      priceSnapshot: (json['priceSnapshot'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coinId': coinId,
      'symbol': symbol,
      'allocationPercent': allocationPercent,
      'allocatedUsdt': allocatedUsdt,
      'priceSnapshot': priceSnapshot,
      'quantity': quantity,
    };
  }

  DcaCoinEntry copyWith({
    String? coinId,
    String? symbol,
    double? allocationPercent,
    double? allocatedUsdt,
    double? priceSnapshot,
    double? quantity,
  }) {
    return DcaCoinEntry(
      coinId: coinId ?? this.coinId,
      symbol: symbol ?? this.symbol,
      allocationPercent: allocationPercent ?? this.allocationPercent,
      allocatedUsdt: allocatedUsdt ?? this.allocatedUsdt,
      priceSnapshot: priceSnapshot ?? this.priceSnapshot,
      quantity: quantity ?? this.quantity,
    );
  }
}

class DcaTransaction {
  final String id;
  final DateTime dateTime;
  final double inrDeposit;
  final double usdtBuyPriceInr;
  final double totalUsdt;
  final Map<String, DcaCoinEntry> allocations;

  const DcaTransaction({
    required this.id,
    required this.dateTime,
    required this.inrDeposit,
    required this.usdtBuyPriceInr,
    required this.totalUsdt,
    required this.allocations,
  });

  factory DcaTransaction.fromJson(Map<String, dynamic> json) {
    final rawAllocations = json['allocations'];
    final parsedAllocations = <String, DcaCoinEntry>{};

    if (rawAllocations is Map) {
      rawAllocations.forEach((key, value) {
        if (value is Map) {
          final entry = DcaCoinEntry.fromJson(Map<String, dynamic>.from(value));
          parsedAllocations[key.toString().toUpperCase()] = entry;
        }
      });
    }

    return DcaTransaction(
      id: json['id']?.toString() ?? '',
      dateTime:
          DateTime.tryParse(json['dateTime']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      inrDeposit: (json['inrDeposit'] as num?)?.toDouble() ?? 0,
      usdtBuyPriceInr: (json['usdtBuyPriceInr'] as num?)?.toDouble() ?? 0,
      totalUsdt: (json['totalUsdt'] as num?)?.toDouble() ?? 0,
      allocations: parsedAllocations,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dateTime': dateTime.toIso8601String(),
      'inrDeposit': inrDeposit,
      'usdtBuyPriceInr': usdtBuyPriceInr,
      'totalUsdt': totalUsdt,
      'allocations': allocations.map(
        (symbol, entry) => MapEntry(symbol, entry.toJson()),
      ),
    };
  }

  Map<String, double> get priceSnapshot {
    return allocations.map(
      (symbol, entry) => MapEntry(symbol, entry.priceSnapshot),
    );
  }

  DcaTransaction copyWith({
    String? id,
    DateTime? dateTime,
    double? inrDeposit,
    double? usdtBuyPriceInr,
    double? totalUsdt,
    Map<String, DcaCoinEntry>? allocations,
  }) {
    return DcaTransaction(
      id: id ?? this.id,
      dateTime: dateTime ?? this.dateTime,
      inrDeposit: inrDeposit ?? this.inrDeposit,
      usdtBuyPriceInr: usdtBuyPriceInr ?? this.usdtBuyPriceInr,
      totalUsdt: totalUsdt ?? this.totalUsdt,
      allocations: allocations ?? this.allocations,
    );
  }
}

class PortfolioHolding {
  final String coinId;
  final String symbol;
  final double totalInvestment;
  final double totalQuantity;
  final double averageBuyPrice;
  final double currentPrice;
  final double currentPortfolioValue;
  final double profitLoss;
  final double roiPercentage;
  final double currentAllocationPercentage;

  const PortfolioHolding({
    required this.coinId,
    required this.symbol,
    required this.totalInvestment,
    required this.totalQuantity,
    required this.averageBuyPrice,
    required this.currentPrice,
    required this.currentPortfolioValue,
    required this.profitLoss,
    required this.roiPercentage,
    required this.currentAllocationPercentage,
  });

  PortfolioModel toPortfolioModel() {
    return PortfolioModel(
      coinId: coinId,
      symbol: symbol,
      quantity: totalQuantity,
      averageBuyPrice: averageBuyPrice,
      currentPrice: currentPrice,
    );
  }
}

class PortfolioSummary {
  final double totalInrInvestment;
  final double totalUsdtPurchased;
  final double currentPortfolioValue;
  final double totalProfitLoss;
  final double totalRoiPercentage;
  final int totalDcaEntries;

  const PortfolioSummary({
    required this.totalInrInvestment,
    required this.totalUsdtPurchased,
    required this.currentPortfolioValue,
    required this.totalProfitLoss,
    required this.totalRoiPercentage,
    required this.totalDcaEntries,
  });

  static const empty = PortfolioSummary(
    totalInrInvestment: 0,
    totalUsdtPurchased: 0,
    currentPortfolioValue: 0,
    totalProfitLoss: 0,
    totalRoiPercentage: 0,
    totalDcaEntries: 0,
  );
}

class PortfolioSnapshot {
  final PortfolioSummary summary;
  final List<PortfolioHolding> holdings;

  const PortfolioSnapshot({required this.summary, required this.holdings});

  static const empty = PortfolioSnapshot(
    summary: PortfolioSummary.empty,
    holdings: [],
  );
}
