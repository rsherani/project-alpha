import 'package:flutter/material.dart';
import '../services/ai_score_service.dart';

class RiskRadarCard extends StatelessWidget {
  const RiskRadarCard({super.key});

  @override
  Widget build(BuildContext context) {
    final double trendScore = AiScoreService.marketTrendScore;
    final double fearGreedScore = AiScoreService.fearGreedScore;
    final double reserveRiskScore = AiScoreService.reserveRiskScore;
    final double mvrvScore = AiScoreService.mvrvScore;

    final double safetyScore =
        (trendScore + fearGreedScore + reserveRiskScore + mvrvScore) / 4;

    final double riskScore = 100 - safetyScore;

    String riskLevel;
    Color color;
    String message;

    if (riskScore <= 20) {
      riskLevel = 'LOW RISK';
      color = Colors.greenAccent;
      message = 'Market conditions are currently stable.';
    } else if (riskScore <= 40) {
      riskLevel = 'MODERATE RISK';
      color = Colors.lightGreen;
      message = 'Conditions are positive, but stay disciplined.';
    } else if (riskScore <= 60) {
      riskLevel = 'MEDIUM RISK';
      color = Colors.orangeAccent;
      message = 'Volatility is moderate. Manage position size.';
    } else if (riskScore <= 80) {
      riskLevel = 'HIGH RISK';
      color = Colors.deepOrange;
      message = 'Market risk is elevated. Avoid aggressive entries.';
    } else {
      riskLevel = 'EXTREME RISK';
      color = Colors.redAccent;
      message = 'Capital protection should be the priority.';
    }

    return Card(
      color: const Color(0xFF1A2238),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.security,
                  color: Colors.redAccent,
                  size: 32,
                ),
                SizedBox(width: 10),
                Text(
                  'Risk Radar',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Center(
              child: Text(
                riskLevel,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                '${riskScore.round()} / 100',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 18),
            LinearProgressIndicator(
              value: riskScore / 100,
              minHeight: 12,
              color: color,
              backgroundColor: Colors.white12,
            ),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}