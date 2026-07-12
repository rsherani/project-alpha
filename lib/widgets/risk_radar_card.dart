import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';
import '../services/decision_engine_service.dart';

class RiskRadarCard extends StatelessWidget {
  final AiDecisionResult? result;
  const RiskRadarCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final riskLevel = DecisionEngineService.riskLevel;

    Color color = Colors.red;
    if (riskLevel == 'LOW') color = Colors.greenAccent;
    if (riskLevel == 'MODERATE') color = Colors.lightGreen;
    if (riskLevel == 'MEDIUM') color = Colors.amber;
    if (riskLevel == 'HIGH') color = Colors.orange;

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
                Icon(Icons.radar, color: Colors.blueAccent),
                SizedBox(width: 10),
                Text(
                  "RISK RADAR",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              riskLevel,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 10),
            Text("Signal : ${result?.signal ?? 'WAIT'}"),
            const SizedBox(height: 8),
            const Text(
              "Live Computed • Project Alpha",
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
