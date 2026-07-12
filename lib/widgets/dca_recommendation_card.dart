import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';
import '../services/decision_engine_service.dart';

class DcaRecommendationCard extends StatelessWidget {
  final AiDecisionResult? result;
  const DcaRecommendationCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final action = DecisionEngineService.action;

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
                Icon(Icons.add_shopping_cart, color: Colors.cyanAccent),
                SizedBox(width: 10),
                Text(
                  "DCA RECOMMENDATION",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              action,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Based on live AI metrics.",
              style: TextStyle(color: Colors.white54),
            ),
          ],
        ),
      ),
    );
  }
}
