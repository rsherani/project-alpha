import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';

class BitcoinCycleCard extends StatelessWidget {
  final AiDecisionResult? result;
  const BitcoinCycleCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final view = result?.bitcoinCycleView ?? "Accumulation Phase";
    final score = result?.bitcoinCycleScore ?? 50;
    final signal = result?.signal ?? "HOLD";

    Color color = Colors.orange;
    if (signal == "STRONG BUY") color = Colors.greenAccent;
    if (signal == "BUY") color = Colors.green;
    if (signal == "REDUCE RISK") color = Colors.deepOrange;
    if (signal == "SELL") color = Colors.red;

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
                Icon(Icons.currency_bitcoin, color: Colors.amber),
                SizedBox(width: 10),
                Text(
                  "BITCOIN CYCLE",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              view,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 10),
            Text("Score : $score/100"),
            Text("Signal : $signal"),
            const SizedBox(height: 8),
            const Text(
              "Live • Project Alpha model",
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
