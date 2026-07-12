import 'package:flutter/material.dart';
import '../models/coin_model.dart';
import '../utils/formatter.dart';

class CoinDetailCard extends StatelessWidget {
  final CoinModel coin;

  const CoinDetailCard({super.key, required this.coin});

  Color _getChangeColor(double value) {
    return value >= 0 ? Colors.greenAccent : Colors.redAccent;
  }

  Color _getSignalColor(String signal) {
    if (signal.contains('BUY')) return Colors.greenAccent;
    if (signal.contains('SELL')) return Colors.redAccent;
    return Colors.orangeAccent;
  }

  String _formatDateString(String dateString) {
    if (dateString.isEmpty) return 'Unknown';
    try {
      final dt = DateTime.parse(dateString).toLocal();
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    } catch (_) {
      return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    final changeColor = _getChangeColor(coin.priceChange24h);
    final signalColor = _getSignalColor(coin.signal);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A2238),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: changeColor.withValues(alpha: 0.1),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Icon, Symbol, Price, Change
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundImage: NetworkImage(coin.image),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          coin.symbol.toUpperCase(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          coin.name,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatter.usdtPrice(coin.currentPrice),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            coin.trendArrow,
                            style: TextStyle(
                              color: changeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            "${coin.priceChange24h.toStringAsFixed(2)}%",
                            style: TextStyle(
                              color: changeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Divider(color: Colors.white12, height: 1),
              const SizedBox(height: 20),

              // Stats Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 350;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      SizedBox(
                        width: isWide
                            ? (constraints.maxWidth / 2) - 8
                            : constraints.maxWidth,
                        child: _StatRow(
                          title: "Market Cap",
                          value: Formatter.marketCap(coin.marketCap),
                        ),
                      ),
                      SizedBox(
                        width: isWide
                            ? (constraints.maxWidth / 2) - 8
                            : constraints.maxWidth,
                        child: _StatRow(
                          title: "Volume",
                          value: Formatter.marketCap(coin.totalVolume),
                        ),
                      ),
                      SizedBox(
                        width: isWide
                            ? (constraints.maxWidth / 2) - 8
                            : constraints.maxWidth,
                        child: _StatRow(
                          title: "24h High",
                          value: Formatter.usdtPrice(coin.high24h),
                        ),
                      ),
                      SizedBox(
                        width: isWide
                            ? (constraints.maxWidth / 2) - 8
                            : constraints.maxWidth,
                        child: _StatRow(
                          title: "24h Low",
                          value: Formatter.usdtPrice(coin.low24h),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              // Signal and Last Updated
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: signalColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: signalColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.analytics, size: 16, color: signalColor),
                        const SizedBox(width: 8),
                        Text(
                          coin.signal,
                          style: TextStyle(
                            color: signalColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    "Updated: ${_formatDateString(coin.lastUpdated)}",
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String title;
  final String value;

  const _StatRow({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white60, fontSize: 14),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
