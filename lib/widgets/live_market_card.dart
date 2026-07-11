import 'package:flutter/material.dart';
import '../services/crypto_service.dart';

class LiveMarketCard extends StatefulWidget {
  const LiveMarketCard({super.key});

  @override
  State<LiveMarketCard> createState() => _LiveMarketCardState();
}

class _LiveMarketCardState extends State<LiveMarketCard> {
  List<Map<String, dynamic>> coins = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final result = await CryptoService.getMarketData();

      if (!mounted) return;

      setState(() {
        coins = result;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  Color changeColor(double value) {
    return value >= 0 ? Colors.greenAccent : Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Card(
      color: const Color(0xFF1A2238),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "LIVE MARKET",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            ...coins.map(
              (coin) => Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: Row(
                  children: [

                    CircleAvatar(
                      radius: 18,
                      backgroundImage:
                          NetworkImage(coin["image"]),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        coin["symbol"]
                            .toString()
                            .toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),

                    Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.end,
                      children: [
                        Text(
                          "\$${coin["currentPrice"]}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                          ),
                        ),

                        Text(
                          "${coin["priceChange24h"].toStringAsFixed(2)}%",
                          style: TextStyle(
                            color: changeColor(
                              coin["priceChange24h"],
                            ),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}