import 'package:flutter_test/flutter_test.dart';
import 'package:project_alpha/models/coin_model.dart';
import 'package:project_alpha/services/btc_dominance_service.dart';
import 'package:project_alpha/services/decision_engine_service.dart';
import 'package:project_alpha/services/fear_greed_service.dart';

void main() {
  group('DecisionEngineService', () {
    test('calculates final AI score from weighted inputs', () {
      final score = DecisionEngineService.calculateFinalScore(
        marketTrendScore: 70,
        fearGreedScore: 60,
        btcDominance: 52,
        bitcoinCycleScore: 70,
        breadthScore: 75,
      );

      expect(score, 72);
    });

    test('maps final score to BUY, HOLD, WAIT, and REDUCE RISK', () {
      expect(
        DecisionEngineService.signalFromScore(
          score: 75,
          marketTrendScore: 65,
          fearGreedScore: 50,
        ),
        'BUY',
      );
      expect(
        DecisionEngineService.signalFromScore(
          score: 58,
          marketTrendScore: 55,
          fearGreedScore: 45,
        ),
        'HOLD',
      );
      expect(
        DecisionEngineService.signalFromScore(
          score: 45,
          marketTrendScore: 45,
          fearGreedScore: 35,
        ),
        'WAIT',
      );
      expect(
        DecisionEngineService.signalFromScore(
          score: 65,
          marketTrendScore: 28,
          fearGreedScore: 45,
        ),
        'REDUCE RISK',
      );
    });

    test('builds a unified BUY decision from strong public inputs', () {
      final now = DateTime.utc(2026, 7, 11, 10);
      final result = DecisionEngineService.buildDecision(
        now: now,
        coins: [
          _coin('bitcoin', 'BTC', 64122, 4, now),
          _coin('ethereum', 'ETH', 1797, 5, now),
          _coin('binancecoin', 'BNB', 577, 3, now),
          _coin('pancakeswap-token', 'CAKE', 1.42, 2, now),
        ],
        fearGreed: FearGreedData(
          value: 70,
          classification: 'Greed',
          lastUpdated: now,
        ),
        globalMarket: GlobalMarketData(
          btcDominance: 51.5,
          marketCapChange24hUsd: 3,
          checkedAt: now,
        ),
      );

      expect(result.score, greaterThanOrEqualTo(70));
      expect(result.signal, 'BUY');
      expect(result.confidence, greaterThan(60));
      expect(result.sources.where((source) => source.isLive), isNotEmpty);
    });
  });
}

CoinModel _coin(
  String id,
  String symbol,
  double price,
  double change,
  DateTime lastUpdated,
) {
  return CoinModel(
    id: id,
    symbol: symbol,
    name: symbol,
    image: '',
    currentPrice: price,
    marketCap: 1000000,
    totalVolume: 500000,
    priceChange24h: change,
    high24h: price,
    low24h: price,
    lastUpdated: lastUpdated.toIso8601String(),
  );
}
