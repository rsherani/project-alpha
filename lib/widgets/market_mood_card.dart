import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';

class MarketMoodCard extends StatelessWidget {
  final AiDecisionResult? result;
  const MarketMoodCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final mood = result?.marketMood ?? "Neutral";
    final rec = result?.signal ?? "HOLD";
    final score = result?.score ?? 50;

    Color color = Colors.red;
    switch (rec) {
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
                Icon(Icons.show_chart, color: Colors.amberAccent),
                SizedBox(width: 10),
                Text(
                  "MARKET MOOD",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              mood,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 10),
            Text("Score : $score/100"),
            Text("Recommendation : $rec"),
          ],
        ),
      ),
    );
  }
}
