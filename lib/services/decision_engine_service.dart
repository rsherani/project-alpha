import '../models/ai_score_model.dart';
import '../models/coin_model.dart';
import 'ai_score_service.dart';
import 'altseason_service.dart';
import 'bitcoin_cycle_service.dart';
import 'btc_dominance_service.dart';
import 'crypto_service.dart';
import 'fear_greed_service.dart';
import 'market_analysis_service.dart';
import 'market_service.dart';
import 'sentiment_service.dart';
import 'smart_money_service.dart';

class DecisionEngineService {
  static AiDecisionResult? _cachedResult;

  static AiDecisionResult? get cachedResult => _cachedResult;

  static int get score => _cachedResult?.score ?? AiScoreService.score;

  static String get signal =>
      _cachedResult?.signal ?? MarketAnalysisService.overallSignal;

  static String get action {
    if (score >= 80) return 'Continue SIP + Strong DCA';
    if (score >= 65) return 'Continue SIP + Buy on Dips';
    if (score >= 50) return 'Hold + Wait for Confirmation';
    if (score >= 35) return 'Reduce Risk + Keep USDT';
    return 'Avoid New Buying';
  }

  static String get confidence {
    final result = _cachedResult;

    if (result != null) {
      return '${result.confidence}%';
    }

    if (score >= 80) return 'HIGH';
    if (score >= 60) return 'MEDIUM';
    return 'LOW';
  }

  static String get riskLevel {
    if (score >= 80) return 'LOW';
    if (score >= 65) return 'MODERATE';
    if (score >= 50) return 'MEDIUM';
    if (score >= 35) return 'HIGH';
    return 'EXTREME';
  }

  static List<String> get evidence {
    final result = _cachedResult;

    if (result != null) {
      return [
        'Market Trend: ${result.marketTrendScore}/100',
        'Fear & Greed: ${result.fearGreed ?? 'Unavailable'}',
        'BTC Dominance: ${result.btcDominance == null ? 'Unavailable' : '${result.btcDominance!.toStringAsFixed(2)}%'}',
        'AI Score: ${result.score}/100',
      ];
    }

    return [
      'Fear & Greed: ${AiScoreService.fearGreed}',
      'BTC Dominance: ${AiScoreService.btcDominance.toStringAsFixed(2)}%',
      'Altseason Score: ${AiScoreService.altSeason}',
      'AI Score: ${AiScoreService.score}/100',
    ];
  }

  static Map<String, dynamic> get report {
    return {
      'score': score,
      'signal': signal,
      'action': action,
      'confidence': confidence,
      'riskLevel': riskLevel,
      'evidence': evidence,
    };
  }

  static Future<AiDecisionResult> loadLiveDecision() async {
    List<CoinModel> coins;

    try {
      coins = await CryptoService.getMarketData();
    } catch (_) {
      final cached = _cachedResult;

      if (cached != null) {
        final result = cached.copyWith(
          isCached: true,
          statusMessage:
              'Using cached AI data because live market data is unavailable.',
        );
        _applyResult(result);
        return result;
      }

      throw Exception('Live market data is unavailable.');
    }

    FearGreedData? fearGreed;
    GlobalMarketData? globalMarket;
    final unavailableNotes = <String>[];

    try {
      fearGreed = await FearGreedService.getFearGreedData();
    } catch (_) {
      unavailableNotes.add(
        'Fear & Greed Index unavailable; neutral model value used for score.',
      );
    }

    try {
      globalMarket = await BtcDominanceService.getGlobalMarketData();
    } catch (_) {
      unavailableNotes.add(
        'Bitcoin dominance and global market trend unavailable; neutral model value used for score.',
      );
    }

    final result = buildDecision(
      coins: coins,
      fearGreed: fearGreed,
      globalMarket: globalMarket,
      unavailableNotes: unavailableNotes,
    );

    _cachedResult = result;
    _applyResult(result);

    return result;
  }

  static AiDecisionResult buildDecision({
    required List<CoinModel> coins,
    FearGreedData? fearGreed,
    GlobalMarketData? globalMarket,
    List<String> unavailableNotes = const [],
    DateTime? now,
  }) {
    final checkedAt = now ?? DateTime.now().toUtc();
    final marketUpdatedAt = _latestMarketUpdate(coins, checkedAt);
    final weightedChange = weightedMarketChange(coins);
    final marketTrendScore = calculateMarketTrendScore(
      assetChange24h: weightedChange,
      marketCapChange24h: globalMarket?.marketCapChange24hUsd,
    );
    final breadthScore = calculateBreadthScore(coins);
    final bitcoinCycleScore = estimateBitcoinCycleScore(
      btcChange24h: _coin(coins, 'bitcoin')?.priceChange24h ?? 0,
      marketTrendScore: marketTrendScore,
      fearGreedScore: fearGreed?.value,
      marketCapChange24h: globalMarket?.marketCapChange24hUsd,
    );
    final smartMoneyScore = estimateSmartMoneyScore(
      btcChange24h: _coin(coins, 'bitcoin')?.priceChange24h ?? 0,
      weightedMarketChange: weightedChange,
      marketTrendScore: marketTrendScore,
      fearGreedScore: fearGreed?.value,
      marketCapChange24h: globalMarket?.marketCapChange24hUsd,
    );
    final finalScore = calculateFinalScore(
      marketTrendScore: marketTrendScore,
      fearGreedScore: fearGreed?.value,
      btcDominance: globalMarket?.btcDominance,
      bitcoinCycleScore: bitcoinCycleScore,
      breadthScore: breadthScore,
    );
    final finalSignal = signalFromScore(
      score: finalScore,
      marketTrendScore: marketTrendScore,
      fearGreedScore: fearGreed?.value,
    );
    final confidence = calculateConfidence(
      score: finalScore,
      hasFearGreed: fearGreed != null,
      hasDominance: globalMarket != null,
      hasMarketData: coins.isNotEmpty,
    );
    final metricNotes = [
      ...unavailableNotes,
      'MVRV is an estimated model value, not live on-chain data.',
      'Reserve Risk is an estimated model value, not live on-chain data.',
      'Smart Money View is a model estimate based on public market data, not institutional order-flow data.',
      'Bitcoin Cycle View is a model estimate based on live market trend, BTC change, and sentiment.',
    ];

    return AiDecisionResult(
      score: finalScore,
      signal: finalSignal,
      confidence: confidence,
      marketMood: marketMoodFromScore(finalScore),
      smartMoneyView: smartMoneyView(smartMoneyScore, finalSignal),
      bitcoinCycleView: bitcoinCycleView(bitcoinCycleScore, finalSignal),
      bestOpportunity: bestOpportunity(
        coins: coins,
        signal: finalSignal,
        btcDominance: globalMarket?.btcDominance,
      ),
      conclusionHi: conclusionForSignal(finalSignal),
      marketCoins: coins,
      marketTrendChange24h: weightedChange,
      marketTrendScore: marketTrendScore,
      fearGreed: fearGreed?.value,
      fearGreedClassification: fearGreed?.classification,
      btcDominance: globalMarket?.btcDominance,
      marketCapChange24h: globalMarket?.marketCapChange24hUsd,
      bitcoinCycleScore: bitcoinCycleScore,
      smartMoneyScore: smartMoneyScore,
      isCached: false,
      lastUpdated: checkedAt,
      statusMessage: unavailableNotes.isEmpty
          ? 'Live public data loaded.'
          : 'Live market data loaded with unavailable metrics clearly marked.',
      sources: [
        AiDataSourceStatus(
          metric: 'BTC, ETH, BNB, CAKE prices',
          source: 'CoinGecko Markets',
          lastUpdated: marketUpdatedAt,
          status: 'Live',
          note: 'Live prices and 24-hour changes.',
        ),
        AiDataSourceStatus(
          metric: 'Fear & Greed Index',
          source: 'Alternative.me',
          lastUpdated: fearGreed?.lastUpdated,
          status: fearGreed == null ? 'Unavailable' : 'Live',
          note: fearGreed == null
              ? 'Neutral score used for calculation.'
              : fearGreed.classification,
        ),
        AiDataSourceStatus(
          metric: 'Bitcoin Dominance',
          source: 'CoinGecko Global',
          lastUpdated: globalMarket?.checkedAt,
          status: globalMarket == null ? 'Unavailable' : 'Live',
          note: globalMarket == null
              ? 'Neutral dominance used for calculation.'
              : '${globalMarket.btcDominance.toStringAsFixed(2)}%',
        ),
        AiDataSourceStatus(
          metric: 'Overall Crypto Market Trend',
          source: globalMarket == null
              ? 'Project Alpha model'
              : 'CoinGecko Global',
          lastUpdated: globalMarket?.checkedAt ?? marketUpdatedAt,
          status: globalMarket == null ? 'Estimated' : 'Live',
          note: globalMarket == null
              ? 'Estimated from live coin price changes.'
              : '${globalMarket.marketCapChange24hUsd?.toStringAsFixed(2) ?? 'N/A'}% 24h market-cap change.',
        ),
        const AiDataSourceStatus(
          metric: 'MVRV',
          source: 'Project Alpha model',
          lastUpdated: null,
          status: 'Estimated',
          note: 'No reliable free live source connected.',
        ),
        const AiDataSourceStatus(
          metric: 'Reserve Risk',
          source: 'Project Alpha model',
          lastUpdated: null,
          status: 'Estimated',
          note: 'No reliable free live source connected.',
        ),
      ],
      metricNotes: metricNotes,
    );
  }

  static int calculateFinalScore({
    required int marketTrendScore,
    required int? fearGreedScore,
    required double? btcDominance,
    required int bitcoinCycleScore,
    required int breadthScore,
  }) {
    final sentimentScore = fearGreedScore ?? 50;
    final dominanceScore = btcDominance == null
        ? 50
        : _dominanceHealthScore(btcDominance);
    final calculated =
        (marketTrendScore * 0.30) +
        (sentimentScore * 0.20) +
        (dominanceScore * 0.10) +
        (bitcoinCycleScore * 0.20) +
        (breadthScore * 0.20);

    return calculated.round().clamp(0, 100);
  }

  static String signalFromScore({
    required int score,
    required int marketTrendScore,
    required int? fearGreedScore,
  }) {
    if (marketTrendScore <= 30 ||
        (fearGreedScore != null && fearGreedScore <= 20)) {
      return 'REDUCE RISK';
    }

    if (score >= 70 && marketTrendScore >= 55) {
      return 'BUY';
    }

    if (score >= 55) {
      return 'HOLD';
    }

    if (score >= 40) {
      return 'WAIT';
    }

    return 'REDUCE RISK';
  }

  static int calculateMarketTrendScore({
    required double assetChange24h,
    required double? marketCapChange24h,
  }) {
    final assetScore = _scoreFromPercentChange(assetChange24h, multiplier: 6);
    final globalScore = marketCapChange24h == null
        ? assetScore
        : _scoreFromPercentChange(marketCapChange24h, multiplier: 5);

    return ((assetScore * 0.65) + (globalScore * 0.35)).round().clamp(0, 100);
  }

  static int calculateBreadthScore(List<CoinModel> coins) {
    if (coins.isEmpty) {
      return 50;
    }

    final positiveCount = coins
        .where((coin) => coin.priceChange24h >= 0)
        .length;

    return ((positiveCount / coins.length) * 100).round().clamp(0, 100);
  }

  static int estimateBitcoinCycleScore({
    required double btcChange24h,
    required int marketTrendScore,
    required int? fearGreedScore,
    required double? marketCapChange24h,
  }) {
    final btcScore = _scoreFromPercentChange(btcChange24h, multiplier: 5);
    final marketScore = marketCapChange24h == null
        ? marketTrendScore
        : _scoreFromPercentChange(marketCapChange24h, multiplier: 4);
    final sentiment = fearGreedScore ?? 50;

    return ((btcScore * 0.35) +
            (marketTrendScore * 0.35) +
            (marketScore * 0.15) +
            (sentiment * 0.15))
        .round()
        .clamp(0, 100);
  }

  static int estimateSmartMoneyScore({
    required double btcChange24h,
    required double weightedMarketChange,
    required int marketTrendScore,
    required int? fearGreedScore,
    required double? marketCapChange24h,
  }) {
    final relativeBtcStrength = btcChange24h - weightedMarketChange;
    final marketScore = marketCapChange24h == null
        ? marketTrendScore
        : _scoreFromPercentChange(marketCapChange24h, multiplier: 5);
    final fearBonus = (fearGreedScore ?? 50) < 35 && marketTrendScore >= 45
        ? 8
        : 0;
    final score =
        50 + (relativeBtcStrength * 5) + ((marketScore - 50) * 0.6) + fearBonus;

    return score.round().clamp(0, 100);
  }

  static int calculateConfidence({
    required int score,
    required bool hasFearGreed,
    required bool hasDominance,
    required bool hasMarketData,
  }) {
    final liveSourceScore = [
      hasMarketData,
      hasFearGreed,
      hasDominance,
    ].where((available) => available).length;
    final scoreDistance = (score - 50).abs();
    final confidence = 45 + (liveSourceScore * 10) + (scoreDistance * 0.5);

    return confidence.round().clamp(35, 92);
  }

  static double weightedMarketChange(List<CoinModel> coins) {
    const weights = {
      'bitcoin': 0.45,
      'ethereum': 0.30,
      'binancecoin': 0.15,
      'pancakeswap-token': 0.10,
    };
    double weightedTotal = 0;
    double usedWeight = 0;

    for (final coin in coins) {
      final weight = weights[coin.id] ?? 0;

      if (weight == 0) continue;

      weightedTotal += coin.priceChange24h * weight;
      usedWeight += weight;
    }

    if (usedWeight == 0) {
      return 0;
    }

    return weightedTotal / usedWeight;
  }

  static String marketMoodFromScore(int score) {
    if (score >= 75) return 'Bullish';
    if (score >= 60) return 'Constructive';
    if (score >= 45) return 'Neutral';
    if (score >= 35) return 'Weak';
    return 'Risk-off';
  }

  static String smartMoneyView(int smartMoneyScore, String signal) {
    if (smartMoneyScore >= 70) {
      return 'Model estimate: smart money looks supportive.';
    }

    if (smartMoneyScore >= 50) {
      return 'Model estimate: smart money looks neutral.';
    }

    if (signal == 'REDUCE RISK') {
      return 'Model estimate: risk-off flow, protect capital.';
    }

    return 'Model estimate: weak accumulation signal.';
  }

  static String bitcoinCycleView(int bitcoinCycleScore, String signal) {
    if (bitcoinCycleScore >= 75) {
      return 'Model estimate: accumulation to early bull zone.';
    }

    if (bitcoinCycleScore >= 55) {
      return 'Model estimate: constructive cycle zone.';
    }

    if (bitcoinCycleScore >= 40) {
      return 'Model estimate: neutral cycle zone.';
    }

    if (signal == 'REDUCE RISK') {
      return 'Model estimate: cycle risk is elevated.';
    }

    return 'Model estimate: wait for cycle confirmation.';
  }

  static String bestOpportunity({
    required List<CoinModel> coins,
    required String signal,
    required double? btcDominance,
  }) {
    if (signal == 'REDUCE RISK') {
      return 'USDT / Capital protection';
    }

    if (signal == 'WAIT') {
      return 'BTC confirmation first';
    }

    final altSeason = btcDominance == null
        ? 45
        : AltSeasonService.calculate(btcDominance);
    CoinModel? bestCoin;
    double bestScore = double.negativeInfinity;

    for (final coin in coins) {
      double coinScore = 50 + (coin.priceChange24h * 8);

      if (coin.id == 'bitcoin' && (btcDominance ?? 50) >= 55) {
        coinScore += 8;
      }

      if (coin.id != 'bitcoin' && altSeason >= 70) {
        coinScore += 8;
      }

      if (coinScore > bestScore) {
        bestScore = coinScore;
        bestCoin = coin;
      }
    }

    if (bestCoin == null) {
      return 'BTC';
    }

    return '${bestCoin.symbol.toUpperCase()} (${bestCoin.priceChange24h >= 0 ? '+' : ''}${bestCoin.priceChange24h.toStringAsFixed(2)}%)';
  }

  static String conclusionForSignal(String signal) {
    switch (signal) {
      case 'BUY':
        return 'Market setup positive hai. Discipline ke saath SIP/DCA continue kar sakte hain.';
      case 'HOLD':
        return 'Market theek hai, lekin aggressive buying se pehle confirmation ka wait karein.';
      case 'WAIT':
        return 'Abhi patience better hai. Clear trend aane tak watchlist ready rakhein.';
      default:
        return 'Risk high hai. Capital protect karein aur fresh buying slow rakhein.';
    }
  }

  static void _applyResult(AiDecisionResult result) {
    AiScoreService.applyDecision(result);

    final btc = _coin(result.marketCoins, 'bitcoin');
    final eth = _coin(result.marketCoins, 'ethereum');
    final bnb = _coin(result.marketCoins, 'binancecoin');
    final cake = _coin(result.marketCoins, 'pancakeswap-token');

    MarketService.updatePrices(
      btc: btc?.currentPrice ?? MarketService.btcPrice,
      eth: eth?.currentPrice ?? MarketService.ethPrice,
      bnb: bnb?.currentPrice ?? MarketService.bnbPrice,
      cake: cake?.currentPrice ?? MarketService.cakePrice,
      btcChange: btc?.priceChange24h,
      ethChange: eth?.priceChange24h,
      bnbChange: bnb?.priceChange24h,
      cakeChange: cake?.priceChange24h,
      updatedAt: result.lastUpdated,
    );

    MarketService.marketMood = result.marketMood;
    MarketService.aiConclusion = result.conclusionHi;
    MarketService.smartMoney = result.smartMoneyView;
    MarketService.bestOpportunity = result.bestOpportunity;
    MarketService.riskLevel = result.signal == 'REDUCE RISK'
        ? 'HIGH'
        : 'MANAGED';
    MarketService.bitcoinCycle = result.bitcoinCycleView;

    BitcoinCycleService.update(
      result.bitcoinCycleScore,
      status: 'Estimated',
      source: 'Project Alpha model using live public data',
      updatedAt: result.lastUpdated,
    );
    SentimentService.update(result.fearGreed ?? result.marketTrendScore);
    SmartMoneyService.updateMetadata(
      status: 'Estimated',
      source: 'Project Alpha model using live public data',
      updatedAt: result.lastUpdated,
    );
  }

  static int _scoreFromPercentChange(
    double change, {
    required double multiplier,
  }) {
    return (50 + (change * multiplier)).round().clamp(0, 100);
  }

  static int _dominanceHealthScore(double dominance) {
    final distanceFromBalanced = (dominance - 52).abs();

    return (100 - (distanceFromBalanced * 3)).round().clamp(35, 100);
  }

  static CoinModel? _coin(List<CoinModel> coins, String id) {
    for (final coin in coins) {
      if (coin.id == id) {
        return coin;
      }
    }

    return null;
  }

  static DateTime _latestMarketUpdate(
    List<CoinModel> coins,
    DateTime fallback,
  ) {
    DateTime latest = fallback;

    for (final coin in coins) {
      final parsed = DateTime.tryParse(coin.lastUpdated);

      if (parsed != null && parsed.isAfter(latest)) {
        latest = parsed;
      }
    }

    return latest;
  }
}
