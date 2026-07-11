import 'package:flutter/material.dart';
import '../models/ai_score_model.dart';
import '../services/ai_score_service.dart';

class AiScoreCard extends StatelessWidget {
  final AiDecisionResult? result;

  const AiScoreCard({super.key, this.result});

  Color getScoreColor(int score) {
    if (score >= 80) return Colors.greenAccent;
    if (score >= 65) return Colors.lightGreen;
    if (score >= 50) return Colors.orangeAccent;
    if (score >= 35) return Colors.deepOrange;
    return Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    final decision = result ?? AiScoreService.latestResult;
    final int score = decision?.score ?? AiScoreService.totalScore;
    final Color scoreColor = getScoreColor(score);
    final String signal = decision?.signal ?? AiScoreService.signal;
    final String condition =
        decision?.marketMood ?? AiScoreService.marketCondition;

    return Card(
      color: const Color(0xFF1A2238),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "AI SCORE",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Text(
              "$score / 100",
              style: TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.bold,
                color: scoreColor,
              ),
            ),

            const SizedBox(height: 12),

            LinearProgressIndicator(
              value: score / 100,
              minHeight: 12,
              borderRadius: BorderRadius.circular(12),
              color: scoreColor,
              backgroundColor: Colors.white12,
            ),

            const SizedBox(height: 20),

            Text(
              signal,
              style: TextStyle(
                fontSize: 22,
                color: scoreColor,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              condition,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),

            if (decision != null) ...[
              const SizedBox(height: 18),
              _InfoRow(label: "Confidence", value: "${decision.confidence}%"),
              _InfoRow(label: "Smart Money", value: decision.smartMoneyView),
              _InfoRow(
                label: "Bitcoin Cycle",
                value: decision.bitcoinCycleView,
              ),
              _InfoRow(
                label: "Best Opportunity",
                value: decision.bestOpportunity,
              ),
              const SizedBox(height: 14),
              Text(
                decision.conclusionHi,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  decision.statusMessage,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
              const SizedBox(height: 10),
              ...decision.sources.map((source) => _SourceLine(source: source)),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 122,
            child: Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceLine extends StatelessWidget {
  final AiDataSourceStatus source;

  const _SourceLine({required this.source});

  @override
  Widget build(BuildContext context) {
    final color = source.isLive
        ? Colors.greenAccent
        : source.isEstimated
        ? Colors.orangeAccent
        : Colors.redAccent;

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "${source.metric}: ${source.status} • ${source.source}"
              "${source.lastUpdated == null ? '' : ' • ${_formatDate(source.lastUpdated!)}'}",
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 12,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime value) {
    final local = value.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return "${local.year}-$month-$day $hour:$minute";
  }
}
