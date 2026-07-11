import 'package:flutter/material.dart';

import '../models/ai_score_model.dart';
import '../screens/project_alpha_service.dart';

class AlphaBrainCard extends StatelessWidget {
  final AiDecisionResult? result;

  const AlphaBrainCard({super.key, this.result});

  @override
  Widget build(BuildContext context) {
    final int score = result?.score ?? ProjectAlphaService.score;
    final String signal = result?.signal ?? ProjectAlphaService.finalSignal;
    final String summary = result?.conclusionHi ?? ProjectAlphaService.summary;

    final Color color = score >= 80
        ? Colors.greenAccent
        : score >= 60
        ? Colors.lightGreen
        : score >= 40
        ? Colors.orangeAccent
        : Colors.redAccent;

    return Card(
      color: const Color(0xFF1A2238),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.psychology, size: 32, color: Colors.cyanAccent),
                SizedBox(width: 12),
                Text(
                  'ALPHA BRAIN',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              '$score / 100',
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(
              value: score / 100,
              minHeight: 12,
              color: color,
              backgroundColor: Colors.white12,
            ),
            const SizedBox(height: 18),
            Text(
              signal,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              summary,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 15,
                height: 1.4,
              ),
            ),
            if (result != null) ...[
              const SizedBox(height: 10),
              Text(
                "Confidence: ${result!.confidence}% • ${result!.marketMood}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
