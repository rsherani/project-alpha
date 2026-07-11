import 'package:flutter/material.dart';

import '../models/coin_model.dart';
import '../services/crypto_service.dart';
import '../widgets/watchlist_card.dart';
import '../widgets/loading_widget.dart';

class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key});

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  List<CoinModel> coins = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCoins();
  }

  Future<void> loadCoins() async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        title: const Text("Watchlist"),
        centerTitle: true,
      ),
      body: loading
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: loadCoins,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: coins.length,
                itemBuilder: (context, index) {
                  return WatchlistCard(
                    coin: coins[index],
                  );
                },
              ),
            ),
    );
  }
}