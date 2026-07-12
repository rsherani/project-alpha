import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';

class SmartMoneyCard extends StatelessWidget {
  final AiDecisionResult? result;
  const SmartMoneyCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final view = result?.smartMoneyView ?? "Neutral";
    final score = result?.smartMoneyScore ?? 50;
    final signal = result?.signal ?? "HOLD";

    Color color = Colors.red;
    switch (signal) {
      case "STRONG BUY":
        color = Colors.greenAccent;
        break;
      case "BUY":
        color = Colors.green;
        break;
      case "HOLD":
        color = Colors.orange;
        break;
      default:
        color = Colors.redAccent;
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
                Icon(Icons.account_balance, color: Colors.cyanAccent),
                SizedBox(width: 10),
                Text(
                  "SMART MONEY",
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
              "Live Data • Project Alpha model",
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
