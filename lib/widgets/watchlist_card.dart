import 'package:flutter/material.dart';
import '../models/coin_model.dart';

class WatchlistCard extends StatelessWidget {
  final CoinModel coin;

  const WatchlistCard({
    super.key,
    required this.coin,
  });

  @override
  Widget build(BuildContext context) {
    final bool positive = coin.priceChange24h >= 0;

    return Card(
      color: const Color(0xFF1A2238),
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(coin.image),
        ),
        title: Text(
          coin.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          coin.symbol.toUpperCase(),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              "\$${coin.currentPrice.toStringAsFixed(2)}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              "${positive ? "+" : ""}${coin.priceChange24h.toStringAsFixed(2)}%",
              style: TextStyle(
                color: positive
                    ? Colors.greenAccent
                    : Colors.redAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}