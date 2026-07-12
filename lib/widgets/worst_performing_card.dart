import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';

class WorstPerformingCard extends StatelessWidget {
  final AiDecisionResult? result;
  const WorstPerformingCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    String coin = "N/A";
    double drop = 0.0;

    if (result != null && result!.marketCoins.isNotEmpty) {
      final coins = List.of(result!.marketCoins);
      coins.sort((a, b) => a.priceChange24h.compareTo(b.priceChange24h));
      coin = coins.first.symbol;
      drop = coins.first.priceChange24h;
    }

    return Card(
      color: const Color(0xFF1A2238),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.trending_down, color: Colors.redAccent),
                SizedBox(width: 10),
                Text(
                  "WORST PERFORMING",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              coin,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Drop: ${drop.toStringAsFixed(2)}%",
              style: const TextStyle(color: Colors.redAccent),
            ),
          ],
        ),
      ),
    );
  }
}
