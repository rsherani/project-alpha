import 'package:flutter/material.dart';

import '../services/smart_money_service.dart';

class SmartMoneyCard extends StatelessWidget {
  const SmartMoneyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final data = SmartMoneyService.report();

    Color color = Colors.red;

    switch (data["signal"]) {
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
              data["trend"],
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 10),
            Text("Score : ${data["score"]}/100"),
            Text("Signal : ${data["signal"]}"),
            const SizedBox(height: 8),
            Text(
              "${data["status"]} • ${data["source"]}",
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
