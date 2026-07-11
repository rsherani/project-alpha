import 'package:flutter/material.dart';

class Helpers {
  Helpers._();

  static Color changeColor(double value) {
    return value >= 0
        ? Colors.greenAccent
        : Colors.redAccent;
  }

  static IconData trendIcon(double value) {
    return value >= 0
        ? Icons.trending_up
        : Icons.trending_down;
  }

  static String signalFromScore(int score) {
    if (score >= 80) return "STRONG BUY";
    if (score >= 65) return "BUY";
    if (score >= 50) return "HOLD";
    return "SELL";
  }

  static Color signalColor(String signal) {
    switch (signal) {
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

  static String marketStatus(double fearGreed) {
    if (fearGreed >= 75) return "Extreme Greed";
    if (fearGreed >= 55) return "Greed";
    if (fearGreed >= 45) return "Neutral";
    if (fearGreed >= 25) return "Fear";
    return "Extreme Fear";
  }
}