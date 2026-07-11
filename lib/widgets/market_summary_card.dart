import 'package:flutter/material.dart';
import '../services/market_service.dart';

class MarketSummaryCard extends StatelessWidget {
  const MarketSummaryCard({super.key});

  Color _color(double value) {
    return value >= 0 ? Colors.greenAccent : Colors.redAccent;
  }

  Widget _tile(
    String coin,
    double price,
    double change,
  ) {
    return Expanded(
      child: Card(
        color: const Color(0xFF1A2238),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 10,
          ),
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
    return Column(
      children: [

        Row(
          children: [

            _tile(
              "BTC",
              MarketService.btcPrice,
              2.35,
            ),

            const SizedBox(width: 10),

            _tile(
              "ETH",
              MarketService.ethPrice,
              1.52,
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [

            _tile(
              "BNB",
              MarketService.bnbPrice,
              -0.45,
            ),

            const SizedBox(width: 10),

            _tile(
              "CAKE",
              MarketService.cakePrice,
              3.84,
            ),
          ],
        ),
      ],
    );
  }
}