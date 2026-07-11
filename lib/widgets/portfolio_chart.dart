import 'package:flutter/material.dart';

class PortfolioChart extends StatelessWidget {
  final double investment;
  final double currentValue;

  const PortfolioChart({
    super.key,
    required this.investment,
    required this.currentValue,
  });

  @override
  Widget build(BuildContext context) {
    final double profit = currentValue - investment;

    final bool isProfit = profit >= 0;

    final double progress = investment == 0
        ? 0
        : (currentValue / investment).clamp(0.0, 2.0);

    return Card(
      color: const Color(0xFF1A2238),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            const Text(
              "Portfolio Performance",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            LinearProgressIndicator(
              value: progress > 1 ? 1 : progress,
              minHeight: 12,
              color: isProfit
                  ? Colors.green
                  : Colors.red,
              backgroundColor: Colors.white12,
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [

                Column(
                  children: [
                    const Text("Investment"),
                    Text(
                      "₹${investment.toStringAsFixed(2)}",
                    ),
                  ],
                ),

                Column(
                  children: [
                    const Text("Current"),
                    Text(
                      "₹${currentValue.toStringAsFixed(2)}",
                    ),
                  ],
                ),

                Column(
                  children: [
                    const Text("P/L"),
                    Text(
                      "${isProfit ? '+' : ''}₹${profit.toStringAsFixed(2)}",
                      style: TextStyle(
                        color: isProfit
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}