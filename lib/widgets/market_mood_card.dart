import 'package:flutter/material.dart';

import '../services/market_mood_service.dart';

class MarketMoodCard extends StatelessWidget {
  const MarketMoodCard({super.key});

  @override
  Widget build(BuildContext context) {
    final data = MarketMoodService.report();

    Color color = Colors.red;

    switch (data["recommendation"]) {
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.show_chart,
                    color: Colors.amberAccent),
                SizedBox(width: 10),
                Text(
                  "MARKET MOOD",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              data["mood"],
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 10),
            Text("Score : ${data["score"]}/100"),
            Text("Recommendation : ${data["recommendation"]}"),
          ],
        ),
      ),
    );
  }
}