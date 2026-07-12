import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';
import '../models/coin_model.dart';

class MarketSummaryCard extends StatelessWidget {
  final AiDecisionResult? result;
  const MarketSummaryCard({super.key, this.result});

  Color _color(double value) {
    return value >= 0 ? Colors.greenAccent : Colors.redAccent;
  }

  Widget _tile(String coin, double price, double change) {
    return Expanded(
      child: Card(
        color: const Color(0xFF1A2238),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          child: Column(
            children: [
              Text(
                coin,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "\$${price.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "${change >= 0 ? '+' : ''}${change.toStringAsFixed(2)}%",
                style: TextStyle(
                  color: _color(change),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (result == null || result!.marketCoins.isEmpty) return const SizedBox();

    CoinModel? btc, eth, bnb, cake;
    for (var c in result!.marketCoins) {
      if (c.symbol == 'BTC') btc = c;
      if (c.symbol == 'ETH') eth = c;
      if (c.symbol == 'BNB') bnb = c;
      if (c.symbol == 'CAKE') cake = c;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8, bottom: 8),
          child: Text(
            "MARKET SUMMARY",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        Row(
          children: [
            if (btc != null) _tile("BTC", btc.currentPrice, btc.priceChange24h),
            const SizedBox(width: 10),
            if (eth != null) _tile("ETH", eth.currentPrice, eth.priceChange24h),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (bnb != null) _tile("BNB", bnb.currentPrice, bnb.priceChange24h),
            const SizedBox(width: 10),
            if (cake != null)
              _tile("CAKE", cake.currentPrice, cake.priceChange24h),
          ],
        ),
      ],
    );
  }
}
