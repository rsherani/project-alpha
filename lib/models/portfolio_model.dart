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

class ProfitBookingTransaction {
  final String id;
  final String symbol;
  final double quantitySold;
  final double averageBuyPriceUsed;
  final double sellPrice;
  final double usdtInrRate;
  final double sellValueUsdt;
  final double sellValueInr;
  final double realizedProfitLoss;
  final DateTime dateTime;
  final String note;

  const ProfitBookingTransaction({
    required this.id,
    required this.symbol,
    required this.quantitySold,
    required this.averageBuyPriceUsed,
    required this.sellPrice,
    required this.usdtInrRate,
    required this.sellValueUsdt,
    required this.sellValueInr,
    required this.realizedProfitLoss,
    required this.dateTime,
    this.note = '',
  });

  factory ProfitBookingTransaction.fromJson(Map<String, dynamic> json) {
    return ProfitBookingTransaction(
      id: json['id']?.toString() ?? '',
      symbol: json['symbol']?.toString().toUpperCase() ?? '',
      quantitySold: (json['quantitySold'] as num?)?.toDouble() ?? 0,
      averageBuyPriceUsed:
          (json['averageBuyPriceUsed'] as num?)?.toDouble() ?? 0,
      sellPrice: (json['sellPrice'] as num?)?.toDouble() ?? 0,
      usdtInrRate: (json['usdtInrRate'] as num?)?.toDouble() ?? 0,
      sellValueUsdt: (json['sellValueUsdt'] as num?)?.toDouble() ?? 0,
      sellValueInr: (json['sellValueInr'] as num?)?.toDouble() ?? 0,
      realizedProfitLoss: (json['realizedProfitLoss'] as num?)?.toDouble() ?? 0,
      dateTime:
          DateTime.tryParse(json['dateTime']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      note: json['note']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'quantitySold': quantitySold,
      'averageBuyPriceUsed': averageBuyPriceUsed,
      'sellPrice': sellPrice,
      'usdtInrRate': usdtInrRate,
      'sellValueUsdt': sellValueUsdt,
      'sellValueInr': sellValueInr,
      'realizedProfitLoss': realizedProfitLoss,
      'dateTime': dateTime.toIso8601String(),
      'note': note,
    };
  }

  ProfitBookingTransaction copyWith({
    String? id,
    String? symbol,
    double? quantitySold,
    double? averageBuyPriceUsed,
    double? sellPrice,
    double? usdtInrRate,
    double? sellValueUsdt,
    double? sellValueInr,
    double? realizedProfitLoss,
    DateTime? dateTime,
    String? note,
  }) {
    return ProfitBookingTransaction(
      id: id ?? this.id,
      symbol: symbol ?? this.symbol,
      quantitySold: quantitySold ?? this.quantitySold,
      averageBuyPriceUsed: averageBuyPriceUsed ?? this.averageBuyPriceUsed,
      sellPrice: sellPrice ?? this.sellPrice,
      usdtInrRate: usdtInrRate ?? this.usdtInrRate,
      sellValueUsdt: sellValueUsdt ?? this.sellValueUsdt,
      sellValueInr: sellValueInr ?? this.sellValueInr,
      realizedProfitLoss: realizedProfitLoss ?? this.realizedProfitLoss,
      dateTime: dateTime ?? this.dateTime,
      note: note ?? this.note,
    );
  }
}

class ProfitBookingSettings {
  final double sellPercent40To75;
  final double sellPercent75To120;
  final double sellPercent120To200;
  final double sellPercentAbove200;

  const ProfitBookingSettings({
    required this.sellPercent40To75,
    required this.sellPercent75To120,
    required this.sellPercent120To200,
    required this.sellPercentAbove200,
  });

  const ProfitBookingSettings.defaults()
    : sellPercent40To75 = 10,
      sellPercent75To120 = 15,
      sellPercent120To200 = 20,
      sellPercentAbove200 = 25;

  factory ProfitBookingSettings.fromJson(Map<String, dynamic> json) {
    const defaults = ProfitBookingSettings.defaults();

    return ProfitBookingSettings(
      sellPercent40To75:
          (json['sellPercent40To75'] as num?)?.toDouble() ??
          defaults.sellPercent40To75,
      sellPercent75To120:
          (json['sellPercent75To120'] as num?)?.toDouble() ??
          defaults.sellPercent75To120,
      sellPercent120To200:
          (json['sellPercent120To200'] as num?)?.toDouble() ??
          defaults.sellPercent120To200,
      sellPercentAbove200:
          (json['sellPercentAbove200'] as num?)?.toDouble() ??
          defaults.sellPercentAbove200,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sellPercent40To75': sellPercent40To75,
      'sellPercent75To120': sellPercent75To120,
      'sellPercent120To200': sellPercent120To200,
      'sellPercentAbove200': sellPercentAbove200,
    };
  }

  ProfitBookingSettings copyWith({
    double? sellPercent40To75,
    double? sellPercent75To120,
    double? sellPercent120To200,
    double? sellPercentAbove200,
  }) {
    return ProfitBookingSettings(
      sellPercent40To75: sellPercent40To75 ?? this.sellPercent40To75,
      sellPercent75To120: sellPercent75To120 ?? this.sellPercent75To120,
      sellPercent120To200: sellPercent120To200 ?? this.sellPercent120To200,
      sellPercentAbove200: sellPercentAbove200 ?? this.sellPercentAbove200,
    );
  }
}

class ProfitBookingStageDecision {
  final String signal;
  final double suggestedSellPercentage;
  final String action;

  const ProfitBookingStageDecision({
    required this.signal,
    required this.suggestedSellPercentage,
    required this.action,
  });
}

class ExitSignalDecision {
  final String signal;
  final String riskLevel;
  final double suggestedSellPercentage;
  final String explanationHi;
  final int confidence;

  const ExitSignalDecision({
    required this.signal,
    required this.riskLevel,
    required this.suggestedSellPercentage,
    required this.explanationHi,
    required this.confidence,
  });
}

class ProfitBookingPreview {
  final ProfitBookingTransaction transaction;
  final double averageBuyCost;
  final double remainingQuantity;
  final double remainingInvestment;
  final double updatedAllocationPercentage;

  const ProfitBookingPreview({
    required this.transaction,
    required this.averageBuyCost,
    required this.remainingQuantity,
    required this.remainingInvestment,
    required this.updatedAllocationPercentage,
  });
}

class CoinExitRecommendation {
  final String symbol;
  final double totalQuantity;
  final double averageBuyPrice;
  final double currentPrice;
  final double currentValue;
  final double unrealizedProfitLoss;
  final double roiPercentage;
  final double quantityAlreadySold;
  final double remainingQuantity;
  final double realizedProfit;
  final double suggestedSellQuantity;
  final double suggestedSellPercentage;
  final String suggestedAction;
  final double remainingInvestment;
  final double currentAllocationPercentage;
  final double allocationDeviationPercentage;

  const CoinExitRecommendation({
    required this.symbol,
    required this.totalQuantity,
    required this.averageBuyPrice,
    required this.currentPrice,
    required this.currentValue,
    required this.unrealizedProfitLoss,
    required this.roiPercentage,
    required this.quantityAlreadySold,
    required this.remainingQuantity,
    required this.realizedProfit,
    required this.suggestedSellQuantity,
    required this.suggestedSellPercentage,
    required this.suggestedAction,
    required this.remainingInvestment,
    required this.currentAllocationPercentage,
    required this.allocationDeviationPercentage,
  });
}

class ExitPortfolioSummary {
  final double totalInvestment;
  final double currentValue;
  final double unrealizedProfit;
  final double realizedProfit;
  final double totalCombinedProfit;
  final double portfolioRoiPercentage;
  final double totalBookedAmount;
  final double remainingPortfolioValue;
  final String currentPortfolioRiskLevel;

  const ExitPortfolioSummary({
    required this.totalInvestment,
    required this.currentValue,
    required this.unrealizedProfit,
    required this.realizedProfit,
    required this.totalCombinedProfit,
    required this.portfolioRoiPercentage,
    required this.totalBookedAmount,
    required this.remainingPortfolioValue,
    required this.currentPortfolioRiskLevel,
  });

  static const empty = ExitPortfolioSummary(
    totalInvestment: 0,
    currentValue: 0,
    unrealizedProfit: 0,
    realizedProfit: 0,
    totalCombinedProfit: 0,
    portfolioRoiPercentage: 0,
    totalBookedAmount: 0,
    remainingPortfolioValue: 0,
    currentPortfolioRiskLevel: 'LOW',
  );
}

class ExitDataSourceStatus {
  final String metric;
  final String source;
  final DateTime? lastUpdated;
  final String status;
  final String note;

  const ExitDataSourceStatus({
    required this.metric,
    required this.source,
    required this.lastUpdated,
    required this.status,
    required this.note,
  });
}

class ExitStrategySnapshot {
  final ExitPortfolioSummary summary;
  final ExitSignalDecision signalDecision;
  final List<CoinExitRecommendation> recommendations;
  final List<ProfitBookingTransaction> transactions;
  final List<ExitDataSourceStatus> sourceStatuses;
  final String nextExitTarget;

  const ExitStrategySnapshot({
    required this.summary,
    required this.signalDecision,
    required this.recommendations,
    required this.transactions,
    required this.sourceStatuses,
    required this.nextExitTarget,
  });

  static const empty = ExitStrategySnapshot(
    summary: ExitPortfolioSummary.empty,
    signalDecision: ExitSignalDecision(
      signal: 'HOLD',
      riskLevel: 'LOW',
      suggestedSellPercentage: 0,
      explanationHi:
          'Portfolio data load hone ke baad exit signal calculate hoga.',
      confidence: 0,
    ),
    recommendations: [],
    transactions: [],
    sourceStatuses: [],
    nextExitTarget: 'Add DCA entries to calculate exit targets.',
  );
}
