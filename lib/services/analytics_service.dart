import 'dart:math' as math;

import '../models/ai_score_model.dart';
import '../models/portfolio_model.dart';
import 'dca_service.dart';
import 'portfolio_service.dart';
import 'profit_booking_service.dart';

class AnalyticsService {
  static final List<Map<String, dynamic>> _events = [];

  static void logEvent(String name, {Map<String, dynamic>? parameters}) {
    _events.add({
      "name": name,
      "parameters": parameters ?? {},
      "time": DateTime.now().toIso8601String(),
    });
  }

  static List<Map<String, dynamic>> get events => List.unmodifiable(_events);

  static int get totalEvents => _events.length;

  static void clear() {
    _events.clear();
  }

  static Map<String, dynamic> summary() {
    return {
      "totalEvents": totalEvents,
      "lastEvent": _events.isEmpty ? null : _events.last,
    };
  }

  static Future<ReportsAnalyticsSnapshot> loadStoredSnapshot({
    required ReportsDateFilter filter,
    required Map<String, double> currentPrices,
    required String priceStatus,
    required String priceSource,
    DateTime? priceUpdatedAt,
    ProfitBookingSettings? settings,
    AiDecisionResult? aiDecision,
    DateTime? now,
  }) async {
    final dcaTransactions = await PortfolioService.loadDcaTransactions();
    final profitBookings =
        await ProfitBookingService.loadProfitBookingTransactions();
    final exitSettings = settings ?? await ProfitBookingService.loadSettings();

    return buildReportsSnapshot(
      dcaTransactions: dcaTransactions,
      profitBookings: profitBookings,
      settings: exitSettings,
      filter: filter,
      currentPrices: currentPrices,
      priceStatus: priceStatus,
      priceSource: priceSource,
      priceUpdatedAt: priceUpdatedAt,
      aiDecision: aiDecision,
      now: now,
    );
  }

  static ReportsAnalyticsSnapshot buildReportsSnapshot({
    required List<DcaTransaction> dcaTransactions,
    required List<ProfitBookingTransaction> profitBookings,
    required ProfitBookingSettings settings,
    required ReportsDateFilter filter,
    required Map<String, double> currentPrices,
    required String priceStatus,
    required String priceSource,
    DateTime? priceUpdatedAt,
    AiDecisionResult? aiDecision,
    DateTime? now,
  }) {
    final checkedAt = now ?? DateTime.now();
    final filteredDca =
        dcaTransactions
            .where((transaction) => filter.includes(transaction.dateTime))
            .toList()
          ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    final filteredProfitBookings =
        profitBookings
            .where((transaction) => filter.includes(transaction.dateTime))
            .toList()
          ..sort((a, b) => b.dateTime.compareTo(a.dateTime));

    final requiredSymbols = _symbolsWithHoldings(filteredDca);
    final hasCurrentPrices =
        requiredSymbols.isEmpty ||
        requiredSymbols.every((symbol) => _isValidPrice(currentPrices[symbol]));

    final portfolioSnapshot = DcaService.buildPortfolioSnapshot(
      transactions: filteredDca,
      currentPrices: currentPrices,
    );
    final exitSnapshot = hasCurrentPrices
        ? ProfitBookingService.buildExitSnapshot(
            portfolioSnapshot: portfolioSnapshot,
            profitBookings: filteredProfitBookings,
            settings: settings,
            aiDecision: aiDecision,
          )
        : null;

    final coinPerformance = _buildCoinPerformance(
      portfolioSnapshot: portfolioSnapshot,
      profitBookings: filteredProfitBookings,
      currentPrices: currentPrices,
      hasCurrentPrices: hasCurrentPrices,
    );
    final executiveSummary = _buildExecutiveSummary(
      transactions: filteredDca,
      profitBookings: filteredProfitBookings,
      exitSnapshot: exitSnapshot,
      hasCurrentPrices: hasCurrentPrices,
    );
    final monthlyPerformance = _buildMonthlyPerformance(filteredDca);
    final allocationAnalytics = _buildAllocationAnalytics(coinPerformance);
    final profitBookingAnalytics = _buildProfitBookingAnalytics(
      profitBookings: filteredProfitBookings,
      coinPerformance: coinPerformance,
    );
    final dcaHistoryAnalytics = _buildDcaHistoryAnalytics(filteredDca);
    final aiRiskSummary = _buildAiRiskSummary(
      aiDecision: aiDecision,
      exitSnapshot: exitSnapshot,
      priceStatus: priceStatus,
      priceSource: priceSource,
      priceUpdatedAt: priceUpdatedAt,
      hasCurrentPrices: hasCurrentPrices,
    );
    final bestWorstAnalytics = _buildBestWorstAnalytics(
      coinPerformance: coinPerformance,
      monthlyPerformance: monthlyPerformance,
    );
    final growthPoints = _buildGrowthPoints(
      transactions: filteredDca,
      executiveSummary: executiveSummary,
      hasCurrentPrices: hasCurrentPrices,
      priceStatus: priceStatus,
      now: checkedAt,
    );

    return ReportsAnalyticsSnapshot(
      filter: filter,
      dcaTransactions: List.unmodifiable(filteredDca),
      profitBookings: List.unmodifiable(filteredProfitBookings),
      portfolioSnapshot: portfolioSnapshot,
      exitSnapshot: exitSnapshot,
      executiveSummary: executiveSummary,
      growthPoints: List.unmodifiable(growthPoints),
      monthlyPerformance: List.unmodifiable(monthlyPerformance),
      coinPerformance: List.unmodifiable(coinPerformance),
      allocationAnalytics: allocationAnalytics,
      profitBookingAnalytics: profitBookingAnalytics,
      dcaHistoryAnalytics: dcaHistoryAnalytics,
      aiRiskSummary: aiRiskSummary,
      bestWorstAnalytics: bestWorstAnalytics,
      exportSummary: _buildExportSummary(
        executiveSummary: executiveSummary,
        bestWorstAnalytics: bestWorstAnalytics,
        allocationAnalytics: allocationAnalytics,
      ),
      hasCurrentPrices: hasCurrentPrices,
      priceStatus: priceStatus,
      priceSource: priceSource,
      priceUpdatedAt: priceUpdatedAt,
      generatedAt: checkedAt,
      containsAutomaticTradingAction: false,
    );
  }

  static ReportsExecutiveSummary _buildExecutiveSummary({
    required List<DcaTransaction> transactions,
    required List<ProfitBookingTransaction> profitBookings,
    required ExitStrategySnapshot? exitSnapshot,
    required bool hasCurrentPrices,
  }) {
    final totalInr = transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.inrDeposit,
    );
    final totalUsdt = transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.totalUsdt,
    );
    final realizedProfit = profitBookings.fold<double>(
      0,
      (sum, transaction) => sum + transaction.realizedProfitLoss,
    );
    final currentValue = transactions.isEmpty
        ? 0.0
        : hasCurrentPrices
        ? exitSnapshot?.summary.currentValue
        : null;
    final unrealizedProfit = transactions.isEmpty
        ? 0.0
        : hasCurrentPrices
        ? exitSnapshot?.summary.unrealizedProfit
        : null;
    final totalCombinedProfit = unrealizedProfit == null
        ? null
        : realizedProfit + unrealizedProfit;
    final roi = totalUsdt == 0
        ? 0.0
        : totalCombinedProfit == null
        ? null
        : (totalCombinedProfit / totalUsdt) * 100;

    return ReportsExecutiveSummary(
      totalInrInvested: totalInr,
      totalUsdtPurchased: totalUsdt,
      currentPortfolioValue: currentValue,
      realizedProfit: realizedProfit,
      unrealizedProfit: unrealizedProfit,
      totalCombinedProfit: totalCombinedProfit,
      portfolioRoi: roi,
      totalDcaEntries: transactions.length,
      totalSellEntries: profitBookings.length,
    );
  }

  static List<CoinPerformanceReport> _buildCoinPerformance({
    required PortfolioSnapshot portfolioSnapshot,
    required List<ProfitBookingTransaction> profitBookings,
    required Map<String, double> currentPrices,
    required bool hasCurrentPrices,
  }) {
    final baseRows = <CoinPerformanceReport>[];
    final holdingsBySymbol = {
      for (final holding in portfolioSnapshot.holdings) holding.symbol: holding,
    };

    for (final symbol in DcaService.fixedAllocations.keys) {
      final holding = holdingsBySymbol[symbol];
      final totalInvestment = holding?.totalInvestment ?? 0.0;
      final totalQuantity = holding?.totalQuantity ?? 0.0;
      final averageBuyPrice = holding?.averageBuyPrice ?? 0.0;
      final quantitySold = ProfitBookingService.quantitySoldFor(
        symbol,
        profitBookings,
      );
      final remainingQuantity = math.max(0.0, totalQuantity - quantitySold);
      final currentPrice = _isValidPrice(currentPrices[symbol])
          ? currentPrices[symbol]
          : null;
      final currentValue = currentPrice == null
          ? null
          : remainingQuantity * currentPrice;
      final remainingInvestment = remainingQuantity * averageBuyPrice;
      final unrealizedProfit = currentValue == null
          ? null
          : currentValue - remainingInvestment;
      final realizedProfit = ProfitBookingService.realizedProfitFor(
        symbol,
        profitBookings,
      );
      final combinedProfit = unrealizedProfit == null
          ? null
          : realizedProfit + unrealizedProfit;
      final roi = totalInvestment == 0
          ? 0.0
          : combinedProfit == null
          ? null
          : (combinedProfit / totalInvestment) * 100;

      baseRows.add(
        CoinPerformanceReport(
          symbol: symbol,
          totalInvested: totalInvestment,
          totalQuantity: totalQuantity,
          remainingQuantity: remainingQuantity,
          averageBuyPrice: averageBuyPrice,
          currentPrice: hasCurrentPrices ? currentPrice : null,
          currentValue: hasCurrentPrices ? currentValue : null,
          unrealizedProfitLoss: hasCurrentPrices ? unrealizedProfit : null,
          realizedProfit: realizedProfit,
          roi: hasCurrentPrices ? roi : null,
          currentAllocation: null,
          targetAllocation: (DcaService.fixedAllocations[symbol] ?? 0) * 100,
          allocationDifference: null,
          allocationStatus: hasCurrentPrices ? 'Unavailable' : 'Unavailable',
        ),
      );
    }

    final totalCurrentValue = baseRows.fold<double>(
      0,
      (sum, row) => sum + (row.currentValue ?? 0),
    );

    return baseRows.map((row) {
      final currentAllocation =
          hasCurrentPrices && totalCurrentValue > 0 && row.currentValue != null
          ? (row.currentValue! / totalCurrentValue) * 100
          : null;
      final allocationDifference = currentAllocation == null
          ? null
          : currentAllocation - row.targetAllocation;

      return row.copyWith(
        currentAllocation: currentAllocation,
        allocationDifference: allocationDifference,
        allocationStatus: _allocationStatus(allocationDifference),
      );
    }).toList();
  }

  static AllocationAnalytics _buildAllocationAnalytics(
    List<CoinPerformanceReport> rows,
  ) {
    final reports = rows
        .map(
          (row) => AllocationReport(
            symbol: row.symbol,
            targetAllocation: row.targetAllocation,
            currentAllocation: row.currentAllocation,
            difference: row.allocationDifference,
            status: row.allocationStatus,
          ),
        )
        .toList();
    final available = reports.every((row) => row.currentAllocation != null);

    if (!available) {
      return AllocationAnalytics(
        rows: reports,
        suggestion:
            'Current allocation is unavailable until verified live or cached prices are available. No automatic trading or rebalancing action is taken.',
        hasCurrentAllocation: false,
      );
    }

    final overweight = reports.reduce((a, b) {
      if ((b.difference ?? 0) > (a.difference ?? 0)) return b;
      return a;
    });
    final underweight = reports.reduce((a, b) {
      if ((b.difference ?? 0) < (a.difference ?? 0)) return b;
      return a;
    });
    final maxDeviation = reports.fold<double>(
      0,
      (maxValue, row) => math.max(maxValue, (row.difference ?? 0).abs()),
    );
    final suggestion = maxDeviation < 2
        ? 'Allocation is close to target. No automatic trading or rebalancing action is taken.'
        : 'Manual review: ${overweight.symbol} is overweight by ${(overweight.difference ?? 0).abs().toStringAsFixed(2)}% and ${underweight.symbol} is underweight by ${(underweight.difference ?? 0).abs().toStringAsFixed(2)}%. No automatic trading or rebalancing action is taken.';

    return AllocationAnalytics(
      rows: reports,
      suggestion: suggestion,
      hasCurrentAllocation: true,
    );
  }

  static ProfitBookingAnalytics _buildProfitBookingAnalytics({
    required List<ProfitBookingTransaction> profitBookings,
    required List<CoinPerformanceReport> coinPerformance,
  }) {
    final totalSoldValue = profitBookings.fold<double>(
      0,
      (sum, transaction) => sum + transaction.sellValueUsdt,
    );
    final totalRealizedProfit = profitBookings.fold<double>(
      0,
      (sum, transaction) => sum + transaction.realizedProfitLoss,
    );
    final averageSellPriceByCoin = <String, double?>{};
    final remainingQuantityByCoin = <String, double>{};

    for (final symbol in DcaService.fixedAllocations.keys) {
      final coinBookings = profitBookings.where(
        (transaction) => transaction.symbol == symbol,
      );
      final soldQuantity = coinBookings.fold<double>(
        0,
        (sum, transaction) => sum + transaction.quantitySold,
      );
      final soldValue = coinBookings.fold<double>(
        0,
        (sum, transaction) => sum + transaction.sellValueUsdt,
      );
      averageSellPriceByCoin[symbol] = soldQuantity == 0
          ? null
          : soldValue / soldQuantity;
      final performance = coinPerformance.firstWhere(
        (row) => row.symbol == symbol,
      );
      remainingQuantityByCoin[symbol] = performance.remainingQuantity;
    }

    final bestTransaction = profitBookings.isEmpty
        ? null
        : profitBookings.reduce(
            (a, b) => b.realizedProfitLoss > a.realizedProfitLoss ? b : a,
          );
    final latestTransaction = profitBookings.isEmpty
        ? null
        : profitBookings.reduce(
            (a, b) => b.dateTime.isAfter(a.dateTime) ? b : a,
          );

    return ProfitBookingAnalytics(
      totalSoldValue: totalSoldValue,
      totalRealizedProfit: totalRealizedProfit,
      averageSellPriceByCoin: Map.unmodifiable(averageSellPriceByCoin),
      remainingQuantityByCoin: Map.unmodifiable(remainingQuantityByCoin),
      sellTransactions: profitBookings.length,
      bestTransaction: bestTransaction,
      latestTransaction: latestTransaction,
      containsAutomaticTradingAction: false,
    );
  }

  static DcaHistoryAnalytics _buildDcaHistoryAnalytics(
    List<DcaTransaction> transactions,
  ) {
    if (transactions.isEmpty) {
      return const DcaHistoryAnalytics.empty();
    }

    final ascending = transactions.toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final totalInr = ascending.fold<double>(
      0,
      (sum, transaction) => sum + transaction.inrDeposit,
    );
    final totalRate = ascending.fold<double>(
      0,
      (sum, transaction) => sum + transaction.usdtBuyPriceInr,
    );
    final highestDeposit = ascending.fold<double>(
      ascending.first.inrDeposit,
      (maxValue, transaction) => math.max(maxValue, transaction.inrDeposit),
    );
    final lowestDeposit = ascending.fold<double>(
      ascending.first.inrDeposit,
      (minValue, transaction) => math.min(minValue, transaction.inrDeposit),
    );
    double? averageDaysBetweenEntries;

    if (ascending.length > 1) {
      var totalDays = 0.0;
      for (var index = 1; index < ascending.length; index++) {
        totalDays +=
            ascending[index].dateTime
                .difference(ascending[index - 1].dateTime)
                .inHours /
            24;
      }
      averageDaysBetweenEntries = totalDays / (ascending.length - 1);
    }

    return DcaHistoryAnalytics(
      totalEntries: ascending.length,
      averageInrDeposit: totalInr / ascending.length,
      averageUsdtBuyRate: totalRate / ascending.length,
      highestDeposit: highestDeposit,
      lowestDeposit: lowestDeposit,
      firstDcaDate: ascending.first.dateTime,
      latestDcaDate: ascending.last.dateTime,
      averageDaysBetweenEntries: averageDaysBetweenEntries,
    );
  }

  static List<MonthlyDcaPerformance> _buildMonthlyPerformance(
    List<DcaTransaction> transactions,
  ) {
    final grouped = <String, List<DcaTransaction>>{};
    for (final transaction in transactions) {
      final key = _monthKey(transaction.dateTime);
      grouped.putIfAbsent(key, () => []).add(transaction);
    }

    final rows = <MonthlyDcaPerformance>[];
    final keys = grouped.keys.toList()..sort();

    for (final key in keys) {
      final monthlyTransactions = grouped[key]!
        ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
      final inrInvested = monthlyTransactions.fold<double>(
        0,
        (sum, transaction) => sum + transaction.inrDeposit,
      );
      final usdtPurchased = monthlyTransactions.fold<double>(
        0,
        (sum, transaction) => sum + transaction.totalUsdt,
      );
      final quantities = {
        for (final symbol in DcaService.fixedAllocations.keys)
          symbol: monthlyTransactions.fold<double>(
            0,
            (sum, transaction) =>
                sum + (transaction.allocations[symbol]?.quantity ?? 0),
          ),
      };
      final latestSnapshotPrices = monthlyTransactions.last.priceSnapshot;
      final hasSnapshotPrices = DcaService.fixedAllocations.keys.every(
        (symbol) => _isValidPrice(latestSnapshotPrices[symbol]),
      );
      double? monthEndValue;
      double? profitLoss;
      double? roi;
      var valueStatus = 'Unavailable';

      if (hasSnapshotPrices) {
        final snapshot = DcaService.buildPortfolioSnapshot(
          transactions: monthlyTransactions,
          currentPrices: latestSnapshotPrices,
        );
        monthEndValue = snapshot.summary.currentPortfolioValue;
        profitLoss = monthEndValue - usdtPurchased;
        roi = usdtPurchased == 0 ? 0 : (profitLoss / usdtPurchased) * 100;
        valueStatus = 'Estimated';
      }

      rows.add(
        MonthlyDcaPerformance(
          month: DateTime(
            monthlyTransactions.first.dateTime.year,
            monthlyTransactions.first.dateTime.month,
          ),
          monthKey: key,
          inrInvested: inrInvested,
          usdtPurchased: usdtPurchased,
          quantities: Map.unmodifiable(quantities),
          monthEndPortfolioValue: monthEndValue,
          monthlyProfitLoss: profitLoss,
          monthlyRoi: roi,
          valueStatus: valueStatus,
        ),
      );
    }

    return rows.reversed.toList();
  }

  static AiRiskSummary _buildAiRiskSummary({
    required AiDecisionResult? aiDecision,
    required ExitStrategySnapshot? exitSnapshot,
    required String priceStatus,
    required String priceSource,
    required DateTime? priceUpdatedAt,
    required bool hasCurrentPrices,
  }) {
    final inputs = <AnalyticsInputStatus>[
      AnalyticsInputStatus(
        label: 'Portfolio Prices',
        value: hasCurrentPrices ? 'Available' : 'Unavailable',
        status: hasCurrentPrices ? priceStatus : 'Unavailable',
        source: priceSource,
        lastUpdated: priceUpdatedAt,
        note: hasCurrentPrices
            ? 'Used for current value, unrealized profit, ROI, and allocation.'
            : 'Current-value calculations are hidden until prices are available.',
      ),
    ];

    if (aiDecision == null) {
      inputs.addAll(const [
        AnalyticsInputStatus(
          label: 'AI Score',
          value: 'Unavailable',
          status: 'Unavailable',
          source: 'DecisionEngineService',
          note: 'AI decision data has not loaded.',
        ),
        AnalyticsInputStatus(
          label: 'Current Signal',
          value: 'Unavailable',
          status: 'Unavailable',
          source: 'DecisionEngineService',
          note: 'AI signal unavailable.',
        ),
        AnalyticsInputStatus(
          label: 'Confidence',
          value: 'Unavailable',
          status: 'Unavailable',
          source: 'DecisionEngineService',
          note: 'AI confidence unavailable.',
        ),
        AnalyticsInputStatus(
          label: 'Fear & Greed',
          value: 'Unavailable',
          status: 'Unavailable',
          source: 'Alternative.me',
          note: 'Sentiment input unavailable.',
        ),
        AnalyticsInputStatus(
          label: 'BTC Dominance',
          value: 'Unavailable',
          status: 'Unavailable',
          source: 'CoinGecko Global',
          note: 'Dominance input unavailable.',
        ),
        AnalyticsInputStatus(
          label: 'Bitcoin Cycle',
          value: 'Unavailable',
          status: 'Estimated',
          source: 'Project Alpha model',
          note: 'Model estimate unavailable until AI data loads.',
        ),
        AnalyticsInputStatus(
          label: 'Smart Money',
          value: 'Unavailable',
          status: 'Estimated',
          source: 'Project Alpha model',
          note: 'Model estimate unavailable until AI data loads.',
        ),
        AnalyticsInputStatus(
          label: 'MVRV',
          value: 'Unavailable',
          status: 'Estimated',
          source: 'Project Alpha model',
          note: 'No live on-chain MVRV source connected.',
        ),
        AnalyticsInputStatus(
          label: 'Reserve Risk',
          value: 'Unavailable',
          status: 'Estimated',
          source: 'Project Alpha model',
          note: 'No live Reserve Risk source connected.',
        ),
      ]);
    } else {
      final aiStatus = aiDecision.isCached ? 'Cached' : 'Live';
      inputs.addAll([
        AnalyticsInputStatus(
          label: 'AI Score',
          value: '${aiDecision.score}/100',
          status: aiStatus,
          source: 'DecisionEngineService',
          lastUpdated: aiDecision.lastUpdated,
          note: aiDecision.statusMessage,
        ),
        AnalyticsInputStatus(
          label: 'Current Signal',
          value: aiDecision.signal,
          status: aiStatus,
          source: 'DecisionEngineService',
          lastUpdated: aiDecision.lastUpdated,
          note: aiDecision.conclusionHi,
        ),
        AnalyticsInputStatus(
          label: 'Confidence',
          value: '${aiDecision.confidence}%',
          status: aiStatus,
          source: 'DecisionEngineService',
          lastUpdated: aiDecision.lastUpdated,
          note: 'Model confidence for the current AI signal.',
        ),
        AnalyticsInputStatus(
          label: 'Fear & Greed',
          value: aiDecision.fearGreed == null
              ? 'Unavailable'
              : '${aiDecision.fearGreed} (${aiDecision.fearGreedClassification ?? 'N/A'})',
          status: _sourceStatus(aiDecision, 'Fear & Greed Index'),
          source: _sourceName(aiDecision, 'Fear & Greed Index'),
          lastUpdated: _sourceUpdatedAt(aiDecision, 'Fear & Greed Index'),
          note: _sourceNote(aiDecision, 'Fear & Greed Index'),
        ),
        AnalyticsInputStatus(
          label: 'BTC Dominance',
          value: aiDecision.btcDominance == null
              ? 'Unavailable'
              : '${aiDecision.btcDominance!.toStringAsFixed(2)}%',
          status: _sourceStatus(aiDecision, 'Bitcoin Dominance'),
          source: _sourceName(aiDecision, 'Bitcoin Dominance'),
          lastUpdated: _sourceUpdatedAt(aiDecision, 'Bitcoin Dominance'),
          note: _sourceNote(aiDecision, 'Bitcoin Dominance'),
        ),
        AnalyticsInputStatus(
          label: 'Bitcoin Cycle',
          value: aiDecision.bitcoinCycleView,
          status: 'Estimated',
          source: 'Project Alpha model',
          lastUpdated: aiDecision.lastUpdated,
          note: '${aiDecision.bitcoinCycleScore}/100 model score.',
        ),
        AnalyticsInputStatus(
          label: 'Smart Money',
          value: aiDecision.smartMoneyView,
          status: 'Estimated',
          source: 'Project Alpha model',
          lastUpdated: aiDecision.lastUpdated,
          note: '${aiDecision.smartMoneyScore}/100 model score.',
        ),
        AnalyticsInputStatus(
          label: 'MVRV',
          value: 'Model-only',
          status: 'Estimated',
          source: 'Project Alpha model',
          note: 'No reliable free live on-chain MVRV source connected.',
        ),
        AnalyticsInputStatus(
          label: 'Reserve Risk',
          value: 'Model-only',
          status: 'Estimated',
          source: 'Project Alpha model',
          note: 'No reliable free live Reserve Risk source connected.',
        ),
      ]);
    }

    inputs.addAll([
      AnalyticsInputStatus(
        label: 'Portfolio Risk Meter',
        value: hasCurrentPrices
            ? (exitSnapshot?.summary.currentPortfolioRiskLevel ?? 'LOW')
            : 'Unavailable',
        status: hasCurrentPrices ? 'Estimated' : 'Unavailable',
        source: 'ProfitBookingService',
        note: hasCurrentPrices
            ? 'Derived from ROI, allocation deviation, AI score, and market inputs.'
            : 'Requires current prices.',
      ),
      AnalyticsInputStatus(
        label: 'Current Exit Signal',
        value: hasCurrentPrices
            ? (exitSnapshot?.signalDecision.signal ?? 'HOLD')
            : 'Unavailable',
        status: hasCurrentPrices ? 'Estimated' : 'Unavailable',
        source: 'ProfitBookingService',
        note: hasCurrentPrices
            ? 'Advisory only. No automatic sell is executed.'
            : 'Requires current prices.',
      ),
    ]);

    return AiRiskSummary(inputs: List.unmodifiable(inputs));
  }

  static BestWorstAnalytics _buildBestWorstAnalytics({
    required List<CoinPerformanceReport> coinPerformance,
    required List<MonthlyDcaPerformance> monthlyPerformance,
  }) {
    final currentRows = coinPerformance
        .where((row) => row.totalInvested > 0 && row.roi != null)
        .toList();
    final monthlyRows = monthlyPerformance
        .where((row) => row.monthlyRoi != null)
        .toList();

    CoinPerformanceReport? best;
    CoinPerformanceReport? worst;
    CoinPerformanceReport? highestRoi;
    CoinPerformanceReport? largestUnrealizedProfit;
    CoinPerformanceReport? largestUnrealizedLoss;
    MonthlyDcaPerformance? bestMonth;
    MonthlyDcaPerformance? worstMonth;

    if (currentRows.isNotEmpty) {
      best = currentRows.reduce(
        (a, b) =>
            (b.totalProfitLoss ?? double.negativeInfinity) >
                (a.totalProfitLoss ?? double.negativeInfinity)
            ? b
            : a,
      );
      worst = currentRows.reduce(
        (a, b) =>
            (b.totalProfitLoss ?? double.infinity) <
                (a.totalProfitLoss ?? double.infinity)
            ? b
            : a,
      );
      highestRoi = currentRows.reduce(
        (a, b) =>
            (b.roi ?? double.negativeInfinity) >
                (a.roi ?? double.negativeInfinity)
            ? b
            : a,
      );
      largestUnrealizedProfit = currentRows.reduce(
        (a, b) =>
            (b.unrealizedProfitLoss ?? double.negativeInfinity) >
                (a.unrealizedProfitLoss ?? double.negativeInfinity)
            ? b
            : a,
      );
      largestUnrealizedLoss = currentRows.reduce(
        (a, b) =>
            (b.unrealizedProfitLoss ?? double.infinity) <
                (a.unrealizedProfitLoss ?? double.infinity)
            ? b
            : a,
      );
    }

    if (monthlyRows.isNotEmpty) {
      bestMonth = monthlyRows.reduce(
        (a, b) =>
            (b.monthlyRoi ?? double.negativeInfinity) >
                (a.monthlyRoi ?? double.negativeInfinity)
            ? b
            : a,
      );
      worstMonth = monthlyRows.reduce(
        (a, b) =>
            (b.monthlyRoi ?? double.infinity) <
                (a.monthlyRoi ?? double.infinity)
            ? b
            : a,
      );
    }

    return BestWorstAnalytics(
      bestPerformingCoin: best,
      worstPerformingCoin: worst,
      highestRoiCoin: highestRoi,
      largestUnrealizedProfit: largestUnrealizedProfit,
      largestUnrealizedLoss: largestUnrealizedLoss,
      bestDcaMonth: bestMonth,
      worstDcaMonth: worstMonth,
    );
  }

  static List<PortfolioGrowthPoint> _buildGrowthPoints({
    required List<DcaTransaction> transactions,
    required ReportsExecutiveSummary executiveSummary,
    required bool hasCurrentPrices,
    required String priceStatus,
    required DateTime now,
  }) {
    if (transactions.isEmpty) {
      return const [];
    }

    final ascending = transactions.toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final cumulative = <DcaTransaction>[];
    final points = <PortfolioGrowthPoint>[];

    for (final transaction in ascending) {
      cumulative.add(transaction);
      final snapshotPrices = transaction.priceSnapshot;
      final hasSnapshotPrices = DcaService.fixedAllocations.keys.every(
        (symbol) => _isValidPrice(snapshotPrices[symbol]),
      );
      final invested = cumulative.fold<double>(
        0,
        (sum, item) => sum + item.totalUsdt,
      );
      double? value;
      double? profit;
      var status = 'Unavailable';

      if (hasSnapshotPrices) {
        final snapshot = DcaService.buildPortfolioSnapshot(
          transactions: cumulative,
          currentPrices: snapshotPrices,
        );
        value = snapshot.summary.currentPortfolioValue;
        profit = value - invested;
        status = 'Estimated';
      }

      points.add(
        PortfolioGrowthPoint(
          date: transaction.dateTime,
          investment: invested,
          portfolioValue: value,
          profitLoss: profit,
          status: status,
        ),
      );
    }

    if (hasCurrentPrices && executiveSummary.currentPortfolioValue != null) {
      points.add(
        PortfolioGrowthPoint(
          date: now,
          investment: executiveSummary.totalUsdtPurchased,
          portfolioValue: executiveSummary.currentPortfolioValue,
          profitLoss: executiveSummary.totalCombinedProfit,
          status: priceStatus,
        ),
      );
    }

    return points;
  }

  static ReportsExportSummary _buildExportSummary({
    required ReportsExecutiveSummary executiveSummary,
    required BestWorstAnalytics bestWorstAnalytics,
    required AllocationAnalytics allocationAnalytics,
  }) {
    final rows = [
      'Export is planned; PDF/Excel generation is not implemented in this build.',
      'Total INR invested: ${executiveSummary.totalInrInvested.toStringAsFixed(2)}',
      'Total USDT purchased: ${executiveSummary.totalUsdtPurchased.toStringAsFixed(2)}',
      'Current portfolio value: ${_valueOrUnavailable(executiveSummary.currentPortfolioValue)}',
      'Realized profit: ${executiveSummary.realizedProfit.toStringAsFixed(2)}',
      'Unrealized profit: ${_valueOrUnavailable(executiveSummary.unrealizedProfit)}',
      'Total combined profit: ${_valueOrUnavailable(executiveSummary.totalCombinedProfit)}',
      'Portfolio ROI: ${_valueOrUnavailable(executiveSummary.portfolioRoi)}%',
      'Best performing coin: ${bestWorstAnalytics.bestPerformingCoin?.symbol ?? 'Unavailable'}',
      'Worst performing coin: ${bestWorstAnalytics.worstPerformingCoin?.symbol ?? 'Unavailable'}',
      'Allocation suggestion: ${allocationAnalytics.suggestion}',
    ];

    return ReportsExportSummary(rows: List.unmodifiable(rows));
  }

  static Set<String> _symbolsWithHoldings(List<DcaTransaction> transactions) {
    final symbols = <String>{};
    for (final transaction in transactions) {
      for (final entry in transaction.allocations.entries) {
        if (entry.value.quantity > 0 || entry.value.allocatedUsdt > 0) {
          symbols.add(entry.key);
        }
      }
    }
    return symbols;
  }

  static String _allocationStatus(double? difference) {
    if (difference == null) return 'Unavailable';
    if (difference > 2) return 'Overweight';
    if (difference < -2) return 'Underweight';
    return 'On target';
  }

  static bool _isValidPrice(double? price) {
    return price != null && price > 0 && !price.isNaN && !price.isInfinite;
  }

  static String _monthKey(DateTime dateTime) {
    return '${dateTime.year.toString().padLeft(4, '0')}-${dateTime.month.toString().padLeft(2, '0')}';
  }

  static String _sourceStatus(AiDecisionResult result, String metric) {
    final source = _sourceForMetric(result, metric);
    if (source == null) return result.isCached ? 'Cached' : 'Unavailable';
    if (result.isCached && source.status == 'Live') return 'Cached';
    return source.status;
  }

  static String _sourceName(AiDecisionResult result, String metric) {
    return _sourceForMetric(result, metric)?.source ?? 'Unavailable';
  }

  static DateTime? _sourceUpdatedAt(AiDecisionResult result, String metric) {
    return _sourceForMetric(result, metric)?.lastUpdated;
  }

  static String _sourceNote(AiDecisionResult result, String metric) {
    return _sourceForMetric(result, metric)?.note ?? 'Source unavailable.';
  }

  static AiDataSourceStatus? _sourceForMetric(
    AiDecisionResult result,
    String metric,
  ) {
    for (final source in result.sources) {
      if (source.metric == metric) {
        return source;
      }
    }
    return null;
  }

  static String _valueOrUnavailable(double? value) {
    return value == null ? 'Unavailable' : value.toStringAsFixed(2);
  }
}

class ReportsDateFilter {
  final String label;
  final DateTime? startDate;
  final DateTime? endDate;

  const ReportsDateFilter({required this.label, this.startDate, this.endDate});

  const ReportsDateFilter.allTime()
    : label = 'All Time',
      startDate = null,
      endDate = null;

  factory ReportsDateFilter.lastMonths(int months, DateTime now) {
    return ReportsDateFilter(
      label: months == 1 ? '1 Month' : '$months Months',
      startDate: DateTime(now.year, now.month - months, now.day),
      endDate: now,
    );
  }

  factory ReportsDateFilter.lastYear(DateTime now) {
    return ReportsDateFilter(
      label: '1 Year',
      startDate: DateTime(now.year - 1, now.month, now.day),
      endDate: now,
    );
  }

  factory ReportsDateFilter.custom({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return ReportsDateFilter(
      label: 'Custom',
      startDate: startDate,
      endDate: endDate,
    );
  }

  bool includes(DateTime value) {
    final startsInside = startDate == null || !value.isBefore(startDate!);
    final endsInside = endDate == null || !value.isAfter(endDate!);
    return startsInside && endsInside;
  }
}

class ReportsAnalyticsSnapshot {
  final ReportsDateFilter filter;
  final List<DcaTransaction> dcaTransactions;
  final List<ProfitBookingTransaction> profitBookings;
  final PortfolioSnapshot portfolioSnapshot;
  final ExitStrategySnapshot? exitSnapshot;
  final ReportsExecutiveSummary executiveSummary;
  final List<PortfolioGrowthPoint> growthPoints;
  final List<MonthlyDcaPerformance> monthlyPerformance;
  final List<CoinPerformanceReport> coinPerformance;
  final AllocationAnalytics allocationAnalytics;
  final ProfitBookingAnalytics profitBookingAnalytics;
  final DcaHistoryAnalytics dcaHistoryAnalytics;
  final AiRiskSummary aiRiskSummary;
  final BestWorstAnalytics bestWorstAnalytics;
  final ReportsExportSummary exportSummary;
  final bool hasCurrentPrices;
  final String priceStatus;
  final String priceSource;
  final DateTime? priceUpdatedAt;
  final DateTime generatedAt;
  final bool containsAutomaticTradingAction;

  const ReportsAnalyticsSnapshot({
    required this.filter,
    required this.dcaTransactions,
    required this.profitBookings,
    required this.portfolioSnapshot,
    required this.exitSnapshot,
    required this.executiveSummary,
    required this.growthPoints,
    required this.monthlyPerformance,
    required this.coinPerformance,
    required this.allocationAnalytics,
    required this.profitBookingAnalytics,
    required this.dcaHistoryAnalytics,
    required this.aiRiskSummary,
    required this.bestWorstAnalytics,
    required this.exportSummary,
    required this.hasCurrentPrices,
    required this.priceStatus,
    required this.priceSource,
    required this.priceUpdatedAt,
    required this.generatedAt,
    required this.containsAutomaticTradingAction,
  });
}

class ReportsExecutiveSummary {
  final double totalInrInvested;
  final double totalUsdtPurchased;
  final double? currentPortfolioValue;
  final double realizedProfit;
  final double? unrealizedProfit;
  final double? totalCombinedProfit;
  final double? portfolioRoi;
  final int totalDcaEntries;
  final int totalSellEntries;

  const ReportsExecutiveSummary({
    required this.totalInrInvested,
    required this.totalUsdtPurchased,
    required this.currentPortfolioValue,
    required this.realizedProfit,
    required this.unrealizedProfit,
    required this.totalCombinedProfit,
    required this.portfolioRoi,
    required this.totalDcaEntries,
    required this.totalSellEntries,
  });
}

class PortfolioGrowthPoint {
  final DateTime date;
  final double investment;
  final double? portfolioValue;
  final double? profitLoss;
  final String status;

  const PortfolioGrowthPoint({
    required this.date,
    required this.investment,
    required this.portfolioValue,
    required this.profitLoss,
    required this.status,
  });
}

class MonthlyDcaPerformance {
  final DateTime month;
  final String monthKey;
  final double inrInvested;
  final double usdtPurchased;
  final Map<String, double> quantities;
  final double? monthEndPortfolioValue;
  final double? monthlyProfitLoss;
  final double? monthlyRoi;
  final String valueStatus;

  const MonthlyDcaPerformance({
    required this.month,
    required this.monthKey,
    required this.inrInvested,
    required this.usdtPurchased,
    required this.quantities,
    required this.monthEndPortfolioValue,
    required this.monthlyProfitLoss,
    required this.monthlyRoi,
    required this.valueStatus,
  });
}

class CoinPerformanceReport {
  final String symbol;
  final double totalInvested;
  final double totalQuantity;
  final double remainingQuantity;
  final double averageBuyPrice;
  final double? currentPrice;
  final double? currentValue;
  final double? unrealizedProfitLoss;
  final double realizedProfit;
  final double? roi;
  final double? currentAllocation;
  final double targetAllocation;
  final double? allocationDifference;
  final String allocationStatus;

  const CoinPerformanceReport({
    required this.symbol,
    required this.totalInvested,
    required this.totalQuantity,
    required this.remainingQuantity,
    required this.averageBuyPrice,
    required this.currentPrice,
    required this.currentValue,
    required this.unrealizedProfitLoss,
    required this.realizedProfit,
    required this.roi,
    required this.currentAllocation,
    required this.targetAllocation,
    required this.allocationDifference,
    required this.allocationStatus,
  });

  double? get totalProfitLoss {
    if (unrealizedProfitLoss == null) return null;
    return realizedProfit + unrealizedProfitLoss!;
  }

  CoinPerformanceReport copyWith({
    double? currentAllocation,
    double? allocationDifference,
    String? allocationStatus,
  }) {
    return CoinPerformanceReport(
      symbol: symbol,
      totalInvested: totalInvested,
      totalQuantity: totalQuantity,
      remainingQuantity: remainingQuantity,
      averageBuyPrice: averageBuyPrice,
      currentPrice: currentPrice,
      currentValue: currentValue,
      unrealizedProfitLoss: unrealizedProfitLoss,
      realizedProfit: realizedProfit,
      roi: roi,
      currentAllocation: currentAllocation,
      targetAllocation: targetAllocation,
      allocationDifference: allocationDifference,
      allocationStatus: allocationStatus ?? this.allocationStatus,
    );
  }
}

class AllocationAnalytics {
  final List<AllocationReport> rows;
  final String suggestion;
  final bool hasCurrentAllocation;

  const AllocationAnalytics({
    required this.rows,
    required this.suggestion,
    required this.hasCurrentAllocation,
  });
}

class AllocationReport {
  final String symbol;
  final double targetAllocation;
  final double? currentAllocation;
  final double? difference;
  final String status;

  const AllocationReport({
    required this.symbol,
    required this.targetAllocation,
    required this.currentAllocation,
    required this.difference,
    required this.status,
  });
}

class ProfitBookingAnalytics {
  final double totalSoldValue;
  final double totalRealizedProfit;
  final Map<String, double?> averageSellPriceByCoin;
  final Map<String, double> remainingQuantityByCoin;
  final int sellTransactions;
  final ProfitBookingTransaction? bestTransaction;
  final ProfitBookingTransaction? latestTransaction;
  final bool containsAutomaticTradingAction;

  const ProfitBookingAnalytics({
    required this.totalSoldValue,
    required this.totalRealizedProfit,
    required this.averageSellPriceByCoin,
    required this.remainingQuantityByCoin,
    required this.sellTransactions,
    required this.bestTransaction,
    required this.latestTransaction,
    required this.containsAutomaticTradingAction,
  });
}

class DcaHistoryAnalytics {
  final int totalEntries;
  final double averageInrDeposit;
  final double averageUsdtBuyRate;
  final double highestDeposit;
  final double lowestDeposit;
  final DateTime? firstDcaDate;
  final DateTime? latestDcaDate;
  final double? averageDaysBetweenEntries;

  const DcaHistoryAnalytics({
    required this.totalEntries,
    required this.averageInrDeposit,
    required this.averageUsdtBuyRate,
    required this.highestDeposit,
    required this.lowestDeposit,
    required this.firstDcaDate,
    required this.latestDcaDate,
    required this.averageDaysBetweenEntries,
  });

  const DcaHistoryAnalytics.empty()
    : totalEntries = 0,
      averageInrDeposit = 0,
      averageUsdtBuyRate = 0,
      highestDeposit = 0,
      lowestDeposit = 0,
      firstDcaDate = null,
      latestDcaDate = null,
      averageDaysBetweenEntries = null;
}

class AiRiskSummary {
  final List<AnalyticsInputStatus> inputs;

  const AiRiskSummary({required this.inputs});
}

class AnalyticsInputStatus {
  final String label;
  final String value;
  final String status;
  final String source;
  final DateTime? lastUpdated;
  final String note;

  const AnalyticsInputStatus({
    required this.label,
    required this.value,
    required this.status,
    required this.source,
    this.lastUpdated,
    required this.note,
  });
}

class BestWorstAnalytics {
  final CoinPerformanceReport? bestPerformingCoin;
  final CoinPerformanceReport? worstPerformingCoin;
  final CoinPerformanceReport? highestRoiCoin;
  final CoinPerformanceReport? largestUnrealizedProfit;
  final CoinPerformanceReport? largestUnrealizedLoss;
  final MonthlyDcaPerformance? bestDcaMonth;
  final MonthlyDcaPerformance? worstDcaMonth;

  const BestWorstAnalytics({
    required this.bestPerformingCoin,
    required this.worstPerformingCoin,
    required this.highestRoiCoin,
    required this.largestUnrealizedProfit,
    required this.largestUnrealizedLoss,
    required this.bestDcaMonth,
    required this.worstDcaMonth,
  });
}

class ReportsExportSummary {
  final List<String> rows;

  const ReportsExportSummary({required this.rows});
}
