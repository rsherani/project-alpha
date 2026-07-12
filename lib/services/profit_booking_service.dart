import 'dart:math' as math;

import '../models/ai_score_model.dart';
import '../models/portfolio_model.dart';
import 'dca_service.dart';
import 'portfolio_service.dart';
import 'storage_service.dart';

class ProfitBookingService {
  static const String profitBookingStorageKey =
      'portfolio_profit_booking_transactions_v1';
  static const String exitSettingsStorageKey = 'portfolio_exit_settings_v1';

  static List<ProfitBookingTransaction> _profitBookings = [];
  static ProfitBookingSettings _settings =
      const ProfitBookingSettings.defaults();

  static List<ProfitBookingTransaction> get profitBookings =>
      List.unmodifiable(_profitBookings);

  static ProfitBookingSettings get settings => _settings;

  static String get recommendation {
    final stage = stageForRoi(PortfolioService.roi, settings: _settings);
    return stage.action;
  }

  static double get bookingPercentage {
    return stageForRoi(
      PortfolioService.roi,
      settings: _settings,
    ).suggestedSellPercentage;
  }

  static bool get shouldBook => bookingPercentage > 0;

  static Map<String, dynamic> report() {
    return {
      'roi': PortfolioService.roi,
      'recommendation': recommendation,
      'bookingPercentage': bookingPercentage,
      'shouldBook': shouldBook,
    };
  }

  static Future<List<ProfitBookingTransaction>>
  loadProfitBookingTransactions() async {
    final rawTransactions = await StorageService.readAsync<List<dynamic>>(
      profitBookingStorageKey,
    );

    if (rawTransactions == null) {
      _profitBookings = [];
      return profitBookings;
    }

    _profitBookings =
        rawTransactions
            .whereType<Map>()
            .map(
              (item) => ProfitBookingTransaction.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .where((transaction) => transaction.id.isNotEmpty)
            .toList()
          ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    return profitBookings;
  }

  static Future<void> addProfitBookingTransaction(
    ProfitBookingTransaction transaction,
  ) async {
    await loadProfitBookingTransactions();
    _profitBookings.removeWhere((item) => item.id == transaction.id);
    _profitBookings.add(transaction);
    _sortProfitBookings();
    await _persistProfitBookings();
  }

  static Future<void> updateProfitBookingTransaction(
    ProfitBookingTransaction transaction,
  ) async {
    await loadProfitBookingTransactions();
    final index = _profitBookings.indexWhere(
      (item) => item.id == transaction.id,
    );

    if (index == -1) {
      throw ArgumentError('Profit booking transaction not found');
    }

    _profitBookings[index] = transaction;
    _sortProfitBookings();
    await _persistProfitBookings();
  }

  static Future<void> deleteProfitBookingTransaction(String id) async {
    await loadProfitBookingTransactions();
    _profitBookings.removeWhere((transaction) => transaction.id == id);
    await _persistProfitBookings();
  }

  static Future<ProfitBookingSettings> loadSettings() async {
    final rawSettings = await StorageService.readAsync<Map<String, dynamic>>(
      exitSettingsStorageKey,
    );

    _settings = rawSettings == null
        ? const ProfitBookingSettings.defaults()
        : ProfitBookingSettings.fromJson(rawSettings);

    return _settings;
  }

  static Future<void> saveSettings(ProfitBookingSettings settings) async {
    validateSettings(settings);
    _settings = settings;
    await StorageService.save(exitSettingsStorageKey, settings.toJson());
  }

  static void validateSettings(ProfitBookingSettings settings) {
    for (final value in [
      settings.sellPercent40To75,
      settings.sellPercent75To120,
      settings.sellPercent120To200,
      settings.sellPercentAbove200,
    ]) {
      if (value < 0 || value > 100 || value.isNaN || value.isInfinite) {
        throw ArgumentError('Profit booking percentages must be 0 to 100.');
      }
    }
  }

  static ProfitBookingPreview buildPreview({
    String? id,
    DateTime? dateTime,
    required String symbol,
    required double quantitySold,
    required double sellPrice,
    required double usdtInrRate,
    required PortfolioSnapshot portfolioSnapshot,
    required List<ProfitBookingTransaction> existingTransactions,
    String editingTransactionId = '',
    String note = '',
  }) {
    final cleanSymbol = symbol.trim().toUpperCase();
    _validatePositive(quantitySold, 'Quantity sold');
    _validatePositive(sellPrice, 'Sell price');
    _validatePositive(usdtInrRate, 'USDT to INR rate');

    final holding = _holdingForSymbol(portfolioSnapshot, cleanSymbol);
    if (holding == null || holding.totalQuantity <= 0) {
      throw ArgumentError('No available $cleanSymbol holding found.');
    }

    final alreadySold = quantitySoldFor(
      cleanSymbol,
      existingTransactions,
      excludingId: editingTransactionId,
    );
    final availableQuantity = holding.totalQuantity - alreadySold;

    if (quantitySold > availableQuantity + 0.00000001) {
      throw ArgumentError(
        'Cannot sell more $cleanSymbol than available quantity.',
      );
    }

    final timestamp = dateTime ?? DateTime.now();
    final sellValueUsdt = quantitySold * sellPrice;
    final sellValueInr = sellValueUsdt * usdtInrRate;
    final averageBuyCost = quantitySold * holding.averageBuyPrice;
    final realizedProfitLoss = sellValueUsdt - averageBuyCost;
    final remainingQuantity = math.max(0.0, availableQuantity - quantitySold);
    final remainingInvestment = remainingQuantity * holding.averageBuyPrice;
    final remainingPortfolioValue = portfolioSnapshot.holdings.fold<double>(0, (
      sum,
      item,
    ) {
      final soldForCoin = quantitySoldFor(
        item.symbol,
        existingTransactions,
        excludingId: editingTransactionId,
      );
      final extraSold = item.symbol == cleanSymbol ? quantitySold : 0.0;
      final remaining = math.max(
        0.0,
        item.totalQuantity - soldForCoin - extraSold,
      );
      return sum + (remaining * item.currentPrice);
    });
    final updatedCoinValue = remainingQuantity * holding.currentPrice;
    final updatedAllocation = remainingPortfolioValue == 0
        ? 0.0
        : (updatedCoinValue / remainingPortfolioValue) * 100;

    return ProfitBookingPreview(
      transaction: ProfitBookingTransaction(
        id: id ?? 'sell-${timestamp.microsecondsSinceEpoch}',
        symbol: cleanSymbol,
        quantitySold: quantitySold,
        averageBuyPriceUsed: holding.averageBuyPrice,
        sellPrice: sellPrice,
        usdtInrRate: usdtInrRate,
        sellValueUsdt: sellValueUsdt,
        sellValueInr: sellValueInr,
        realizedProfitLoss: realizedProfitLoss,
        dateTime: timestamp,
        note: note.trim(),
      ),
      averageBuyCost: averageBuyCost,
      remainingQuantity: remainingQuantity,
      remainingInvestment: remainingInvestment,
      updatedAllocationPercentage: updatedAllocation,
    );
  }

  static ExitStrategySnapshot buildExitSnapshot({
    required PortfolioSnapshot portfolioSnapshot,
    required List<ProfitBookingTransaction> profitBookings,
    required ProfitBookingSettings settings,
    AiDecisionResult? aiDecision,
  }) {
    final recommendations = <CoinExitRecommendation>[];

    for (final holding in portfolioSnapshot.holdings) {
      final quantitySold = quantitySoldFor(holding.symbol, profitBookings);
      final remainingQuantity = math.max(
        0.0,
        holding.totalQuantity - quantitySold,
      );
      final remainingInvestment = remainingQuantity * holding.averageBuyPrice;
      final currentValue = remainingQuantity * holding.currentPrice;
      final realizedProfit = realizedProfitFor(holding.symbol, profitBookings);
      final unrealizedProfit = currentValue - remainingInvestment;
      final roi = remainingInvestment == 0
          ? 0.0
          : (unrealizedProfit / remainingInvestment) * 100;
      final stage = stageForRoi(roi, settings: settings);

      recommendations.add(
        CoinExitRecommendation(
          symbol: holding.symbol,
          totalQuantity: holding.totalQuantity,
          averageBuyPrice: holding.averageBuyPrice,
          currentPrice: holding.currentPrice,
          currentValue: currentValue,
          unrealizedProfitLoss: unrealizedProfit,
          roiPercentage: roi,
          quantityAlreadySold: quantitySold,
          remainingQuantity: remainingQuantity,
          realizedProfit: realizedProfit,
          suggestedSellQuantity:
              remainingQuantity * (stage.suggestedSellPercentage / 100),
          suggestedSellPercentage: stage.suggestedSellPercentage,
          suggestedAction: stage.signal,
          remainingInvestment: remainingInvestment,
          currentAllocationPercentage: 0,
          allocationDeviationPercentage: 0,
        ),
      );
    }

    final remainingPortfolioValue = recommendations.fold<double>(
      0,
      (sum, item) => sum + item.currentValue,
    );
    final recommendationsWithAllocation = recommendations.map((item) {
      final currentAllocation = remainingPortfolioValue == 0
          ? 0.0
          : (item.currentValue / remainingPortfolioValue) * 100;
      final targetAllocation =
          (DcaService.fixedAllocations[item.symbol] ?? 0) * 100;
      final deviation = currentAllocation - targetAllocation;

      return CoinExitRecommendation(
        symbol: item.symbol,
        totalQuantity: item.totalQuantity,
        averageBuyPrice: item.averageBuyPrice,
        currentPrice: item.currentPrice,
        currentValue: item.currentValue,
        unrealizedProfitLoss: item.unrealizedProfitLoss,
        roiPercentage: item.roiPercentage,
        quantityAlreadySold: item.quantityAlreadySold,
        remainingQuantity: item.remainingQuantity,
        realizedProfit: item.realizedProfit,
        suggestedSellQuantity: item.suggestedSellQuantity,
        suggestedSellPercentage: item.suggestedSellPercentage,
        suggestedAction: item.suggestedAction,
        remainingInvestment: item.remainingInvestment,
        currentAllocationPercentage: currentAllocation,
        allocationDeviationPercentage: deviation,
      );
    }).toList();

    final realizedProfit = profitBookings.fold<double>(
      0,
      (sum, transaction) => sum + transaction.realizedProfitLoss,
    );
    final unrealizedProfit = recommendationsWithAllocation.fold<double>(
      0,
      (sum, item) => sum + item.unrealizedProfitLoss,
    );
    final bookedAmount = profitBookings.fold<double>(
      0,
      (sum, transaction) => sum + transaction.sellValueUsdt,
    );
    final totalInvestment = portfolioSnapshot.summary.totalUsdtPurchased;
    final combinedProfit = realizedProfit + unrealizedProfit;
    final portfolioRoi = totalInvestment == 0
        ? 0.0
        : (combinedProfit / totalInvestment) * 100;
    final maxCoinRoi = recommendationsWithAllocation.fold<double>(
      0,
      (maxValue, item) => math.max(maxValue, item.roiPercentage),
    );
    final maxAllocationDeviation = recommendationsWithAllocation.fold<double>(
      0,
      (maxValue, item) =>
          math.max(maxValue, item.allocationDeviationPercentage.abs()),
    );
    final signalDecision = calculateRiskAdjustedSignal(
      portfolioRoi: portfolioRoi,
      maxCoinRoi: maxCoinRoi,
      aiScore: aiDecision?.score,
      fearGreed: aiDecision?.fearGreed,
      btcDominance: aiDecision?.btcDominance,
      marketTrendScore: aiDecision?.marketTrendScore,
      bitcoinCycleScore: aiDecision?.bitcoinCycleScore,
      smartMoneyScore: aiDecision?.smartMoneyScore,
      maxAllocationDeviation: maxAllocationDeviation,
      settings: settings,
    );

    final adjustedRecommendations = recommendationsWithAllocation.map((item) {
      final stage = stageForRoi(item.roiPercentage, settings: settings);
      final effectivePercentage = _adjustCoinSellPercentage(
        stage.suggestedSellPercentage,
        signalDecision,
      );
      final action = effectivePercentage == 0
          ? stage.signal
          : signalDecision.signal == 'HOLD' || signalDecision.signal == 'WATCH'
          ? stage.signal
          : signalDecision.signal;

      return CoinExitRecommendation(
        symbol: item.symbol,
        totalQuantity: item.totalQuantity,
        averageBuyPrice: item.averageBuyPrice,
        currentPrice: item.currentPrice,
        currentValue: item.currentValue,
        unrealizedProfitLoss: item.unrealizedProfitLoss,
        roiPercentage: item.roiPercentage,
        quantityAlreadySold: item.quantityAlreadySold,
        remainingQuantity: item.remainingQuantity,
        realizedProfit: item.realizedProfit,
        suggestedSellQuantity:
            item.remainingQuantity * effectivePercentage / 100,
        suggestedSellPercentage: effectivePercentage,
        suggestedAction: action,
        remainingInvestment: item.remainingInvestment,
        currentAllocationPercentage: item.currentAllocationPercentage,
        allocationDeviationPercentage: item.allocationDeviationPercentage,
      );
    }).toList();

    return ExitStrategySnapshot(
      summary: ExitPortfolioSummary(
        totalInvestment: totalInvestment,
        currentValue: remainingPortfolioValue,
        unrealizedProfit: unrealizedProfit,
        realizedProfit: realizedProfit,
        totalCombinedProfit: combinedProfit,
        portfolioRoiPercentage: portfolioRoi,
        totalBookedAmount: bookedAmount,
        remainingPortfolioValue: remainingPortfolioValue,
        currentPortfolioRiskLevel: signalDecision.riskLevel,
      ),
      signalDecision: signalDecision,
      recommendations: adjustedRecommendations,
      transactions: List.unmodifiable(profitBookings),
      sourceStatuses: _sourceStatuses(aiDecision),
      nextExitTarget: nextExitTarget(portfolioRoi, settings),
    );
  }

  static ProfitBookingStageDecision stageForRoi(
    double roi, {
    required ProfitBookingSettings settings,
  }) {
    if (roi < 20) {
      return const ProfitBookingStageDecision(
        signal: 'HOLD',
        suggestedSellPercentage: 0,
        action: 'Hold position',
      );
    }

    if (roi < 40) {
      return const ProfitBookingStageDecision(
        signal: 'WATCH',
        suggestedSellPercentage: 0,
        action: 'Watch next target',
      );
    }

    if (roi < 75) {
      return ProfitBookingStageDecision(
        signal: 'PARTIAL SELL',
        suggestedSellPercentage: settings.sellPercent40To75,
        action: 'Consider partial profit booking',
      );
    }

    if (roi < 120) {
      return ProfitBookingStageDecision(
        signal: 'PARTIAL SELL',
        suggestedSellPercentage: settings.sellPercent75To120,
        action: 'Book a measured portion',
      );
    }

    if (roi < 200) {
      return ProfitBookingStageDecision(
        signal: 'STRONG PROFIT BOOKING',
        suggestedSellPercentage: settings.sellPercent120To200,
        action: 'Strong profit booking zone',
      );
    }

    return ProfitBookingStageDecision(
      signal: 'STRONG PROFIT BOOKING',
      suggestedSellPercentage: settings.sellPercentAbove200,
      action: 'Major profit zone; protect gains',
    );
  }

  static ExitSignalDecision calculateRiskAdjustedSignal({
    required double portfolioRoi,
    required double maxCoinRoi,
    required double maxAllocationDeviation,
    required ProfitBookingSettings settings,
    int? aiScore,
    int? fearGreed,
    double? btcDominance,
    int? marketTrendScore,
    int? bitcoinCycleScore,
    int? smartMoneyScore,
  }) {
    final roiStage = stageForRoi(portfolioRoi, settings: settings);
    var rank = _signalRank(roiStage.signal);

    if (maxCoinRoi >= 75 && rank < 2) {
      rank = 2;
    } else if (maxCoinRoi >= 40 && rank < 1) {
      rank = 1;
    }

    var riskPressure = 0;
    var supportivePressure = 0;

    if (aiScore != null) {
      if (aiScore <= 30) {
        riskPressure += 2;
      } else if (aiScore <= 45) {
        riskPressure += 1;
      } else if (aiScore >= 72) {
        supportivePressure += 1;
      }
    }

    if (fearGreed != null) {
      if (fearGreed >= 80 || fearGreed <= 20) {
        riskPressure += 1;
      } else if (fearGreed >= 35 && fearGreed <= 65) {
        supportivePressure += 1;
      }
    }

    if (btcDominance != null && btcDominance >= 58) {
      riskPressure += 1;
    }

    if (marketTrendScore != null) {
      if (marketTrendScore <= 30) {
        riskPressure += 1;
      } else if (marketTrendScore >= 60) {
        supportivePressure += 1;
      }
    }

    if (bitcoinCycleScore != null) {
      if (bitcoinCycleScore <= 35) {
        riskPressure += 1;
      } else if (bitcoinCycleScore >= 70) {
        supportivePressure += 1;
      }
    }

    if (smartMoneyScore != null) {
      if (smartMoneyScore <= 35) {
        riskPressure += 1;
      } else if (smartMoneyScore >= 70) {
        supportivePressure += 1;
      }
    }

    if (maxAllocationDeviation >= 20) {
      riskPressure += 1;
    }

    final netPressure = riskPressure - supportivePressure;
    if (netPressure >= 3) {
      rank += 2;
    } else if (netPressure >= 1) {
      rank += 1;
    } else if (netPressure <= -2) {
      rank -= 1;
    }

    if (riskPressure >= 6 && (portfolioRoi >= 40 || maxCoinRoi >= 75)) {
      rank = 5;
    }

    final severeRisk =
        (aiScore != null && aiScore <= 30) ||
        (marketTrendScore != null && marketTrendScore <= 25);
    if (portfolioRoi < 20 && maxCoinRoi < 40 && !severeRisk) {
      rank = math.min(rank, 1).toInt();
    }

    rank = rank.clamp(0, 5).toInt();

    final signal = _signalFromRank(rank);
    final sellPercentage = _sellPercentageForSignal(
      signal,
      roiStage.suggestedSellPercentage,
      settings,
    );
    final confidence = (45 + (riskPressure * 8) + (portfolioRoi.abs() * 0.12))
        .round()
        .clamp(35, 92)
        .toInt();

    return ExitSignalDecision(
      signal: signal,
      riskLevel: _riskLevelForSignal(signal),
      suggestedSellPercentage: sellPercentage,
      explanationHi: _explanationForSignal(signal),
      confidence: confidence,
    );
  }

  static double quantitySoldFor(
    String symbol,
    List<ProfitBookingTransaction> transactions, {
    String excludingId = '',
  }) {
    final cleanSymbol = symbol.toUpperCase();
    return transactions
        .where(
          (transaction) =>
              transaction.symbol == cleanSymbol &&
              transaction.id != excludingId,
        )
        .fold<double>(0, (sum, transaction) => sum + transaction.quantitySold);
  }

  static double realizedProfitFor(
    String symbol,
    List<ProfitBookingTransaction> transactions,
  ) {
    final cleanSymbol = symbol.toUpperCase();
    return transactions
        .where((transaction) => transaction.symbol == cleanSymbol)
        .fold<double>(
          0,
          (sum, transaction) => sum + transaction.realizedProfitLoss,
        );
  }

  static double bookedAmountFor(
    String symbol,
    List<ProfitBookingTransaction> transactions,
  ) {
    final cleanSymbol = symbol.toUpperCase();
    return transactions
        .where((transaction) => transaction.symbol == cleanSymbol)
        .fold<double>(0, (sum, transaction) => sum + transaction.sellValueUsdt);
  }

  static String nextExitTarget(
    double portfolioRoi,
    ProfitBookingSettings settings,
  ) {
    if (portfolioRoi < 20) {
      return 'Next target: 20% ROI for WATCH.';
    }

    if (portfolioRoi < 40) {
      return 'Next target: 40% ROI for ${settings.sellPercent40To75.toStringAsFixed(0)}% advisory sell.';
    }

    if (portfolioRoi < 75) {
      return 'Next target: 75% ROI for ${settings.sellPercent75To120.toStringAsFixed(0)}% advisory sell.';
    }

    if (portfolioRoi < 120) {
      return 'Next target: 120% ROI for ${settings.sellPercent120To200.toStringAsFixed(0)}% advisory sell.';
    }

    if (portfolioRoi < 200) {
      return 'Next target: 200% ROI for ${settings.sellPercentAbove200.toStringAsFixed(0)}% advisory sell.';
    }

    return 'Above 200% ROI: protect gains with staged manual booking only.';
  }

  static void _sortProfitBookings() {
    _profitBookings.sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  static Future<void> _persistProfitBookings() async {
    await StorageService.save(
      profitBookingStorageKey,
      _profitBookings.map((transaction) => transaction.toJson()).toList(),
    );
  }

  static PortfolioHolding? _holdingForSymbol(
    PortfolioSnapshot snapshot,
    String symbol,
  ) {
    for (final holding in snapshot.holdings) {
      if (holding.symbol == symbol) {
        return holding;
      }
    }

    return null;
  }

  static void _validatePositive(double value, String label) {
    if (value <= 0 || value.isNaN || value.isInfinite) {
      throw ArgumentError('$label must be greater than zero');
    }
  }

  static double _adjustCoinSellPercentage(
    double stagePercentage,
    ExitSignalDecision signalDecision,
  ) {
    if (stagePercentage == 0) {
      return 0;
    }

    if (signalDecision.signal == 'EXIT') {
      return math.max(stagePercentage, 50);
    }

    if (signalDecision.signal == 'REDUCE RISK') {
      return math.max(stagePercentage, 25);
    }

    if (signalDecision.signal == 'STRONG PROFIT BOOKING') {
      return math.max(stagePercentage, signalDecision.suggestedSellPercentage);
    }

    return stagePercentage;
  }

  static int _signalRank(String signal) {
    switch (signal) {
      case 'WATCH':
        return 1;
      case 'PARTIAL SELL':
        return 2;
      case 'STRONG PROFIT BOOKING':
        return 3;
      case 'REDUCE RISK':
        return 4;
      case 'EXIT':
        return 5;
      case 'HOLD':
      default:
        return 0;
    }
  }

  static String _signalFromRank(int rank) {
    switch (rank) {
      case 1:
        return 'WATCH';
      case 2:
        return 'PARTIAL SELL';
      case 3:
        return 'STRONG PROFIT BOOKING';
      case 4:
        return 'REDUCE RISK';
      case 5:
        return 'EXIT';
      case 0:
      default:
        return 'HOLD';
    }
  }

  static double _sellPercentageForSignal(
    String signal,
    double basePercentage,
    ProfitBookingSettings settings,
  ) {
    switch (signal) {
      case 'PARTIAL SELL':
        return basePercentage;
      case 'STRONG PROFIT BOOKING':
        return math.max(basePercentage, settings.sellPercent120To200);
      case 'REDUCE RISK':
        return math.max(basePercentage, settings.sellPercent120To200);
      case 'EXIT':
        return math.max(basePercentage, 50);
      case 'HOLD':
      case 'WATCH':
      default:
        return 0;
    }
  }

  static String _riskLevelForSignal(String signal) {
    switch (signal) {
      case 'WATCH':
        return 'LOW-MEDIUM';
      case 'PARTIAL SELL':
        return 'MEDIUM';
      case 'STRONG PROFIT BOOKING':
        return 'HIGH';
      case 'REDUCE RISK':
        return 'VERY HIGH';
      case 'EXIT':
        return 'EXTREME';
      case 'HOLD':
      default:
        return 'LOW';
    }
  }

  static String _explanationForSignal(String signal) {
    switch (signal) {
      case 'WATCH':
        return 'Profit zone paas aa raha hai. Abhi position monitor karein, jaldi sell karne ki zarurat nahi.';
      case 'PARTIAL SELL':
        return 'Profit healthy hai. Thoda profit book karke baaki position ride karna sensible ho sakta hai.';
      case 'STRONG PROFIT BOOKING':
        return 'Gains strong hain aur risk badh raha hai. Staged profit booking seriously consider karein.';
      case 'REDUCE RISK':
        return 'Market risk elevated hai. Capital protect karne ke liye manual partial exit consider karein.';
      case 'EXIT':
        return 'Risk extreme zone mein hai. Position aggressively review karein, but sell sirf manual confirmation se.';
      case 'HOLD':
      default:
        return 'Abhi hold zone hai. Profit booking ka signal strong nahi hai, discipline maintain karein.';
    }
  }

  static List<ExitDataSourceStatus> _sourceStatuses(AiDecisionResult? result) {
    if (result == null) {
      return const [
        ExitDataSourceStatus(
          metric: 'AI Score',
          source: 'DecisionEngineService',
          lastUpdated: null,
          status: 'Unavailable',
          note: 'AI decision has not loaded yet.',
        ),
        ExitDataSourceStatus(
          metric: 'Fear & Greed Index',
          source: 'Alternative.me',
          lastUpdated: null,
          status: 'Unavailable',
          note: 'Not used until AI decision loads.',
        ),
        ExitDataSourceStatus(
          metric: 'Bitcoin Cycle',
          source: 'Project Alpha model',
          lastUpdated: null,
          status: 'Estimated',
          note: 'Model estimate only; not live on-chain cycle data.',
        ),
        ExitDataSourceStatus(
          metric: 'Smart Money',
          source: 'Project Alpha model',
          lastUpdated: null,
          status: 'Estimated',
          note: 'Model estimate only; not institutional flow data.',
        ),
        ExitDataSourceStatus(
          metric: 'MVRV',
          source: 'Project Alpha model',
          lastUpdated: null,
          status: 'Estimated',
          note: 'No reliable free live source connected.',
        ),
        ExitDataSourceStatus(
          metric: 'Reserve Risk',
          source: 'Project Alpha model',
          lastUpdated: null,
          status: 'Estimated',
          note: 'No reliable free live source connected.',
        ),
      ];
    }

    final statuses = [
      ExitDataSourceStatus(
        metric: 'AI Score',
        source: 'DecisionEngineService',
        lastUpdated: result.lastUpdated,
        status: result.isCached ? 'Cached' : 'Live',
        note: '${result.score}/100, confidence ${result.confidence}%',
      ),
      ...result.sources.map(
        (source) => ExitDataSourceStatus(
          metric: source.metric,
          source: source.source,
          lastUpdated: source.lastUpdated,
          status: result.isCached && source.status == 'Live'
              ? 'Cached'
              : source.status,
          note: source.note,
        ),
      ),
      ExitDataSourceStatus(
        metric: 'Bitcoin Cycle',
        source: 'Project Alpha model',
        lastUpdated: result.lastUpdated,
        status: 'Estimated',
        note: result.bitcoinCycleView,
      ),
      ExitDataSourceStatus(
        metric: 'Smart Money',
        source: 'Project Alpha model',
        lastUpdated: result.lastUpdated,
        status: 'Estimated',
        note: result.smartMoneyView,
      ),
    ];

    final byMetric = <String, ExitDataSourceStatus>{};
    for (final status in statuses) {
      byMetric[status.metric] = status;
    }

    return byMetric.values.toList();
  }
}
