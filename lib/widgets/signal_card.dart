import 'package:flutter/material.dart';

class SignalCard extends StatelessWidget {
  final String signal;
  final String message;

  const SignalCard({
    super.key,
    required this.signal,
    required this.message,
  });

  Color get signalColor {
    switch (signal.toUpperCase()) {
      case "STRONG BUY":
        return Colors.green;
      case "BUY":
        return Colors.lightGreen;
      case "HOLD":
        return Colors.orange;
      case "SELL":
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  IconData get signalIcon {
    switch (signal.toUpperCase()) {
      case "STRONG BUY":
        return Icons.rocket_launch;
      case "BUY":
        return Icons.trending_up;
      case "HOLD":
        return Icons.pause_circle;
      case "SELL":
        return Icons.warning;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1A2238),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: signalColor.withValues(alpha: 0.2),
              child: Icon(
                signalIcon,
                color: signalColor,
                size: 30,
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    signal,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: signalColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
