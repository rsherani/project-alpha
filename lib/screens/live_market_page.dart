import 'package:flutter/material.dart';
import '../models/coin_model.dart';
import '../services/crypto_service.dart';
import '../widgets/coin_detail_card.dart';

class LiveMarketPage extends StatefulWidget {
  const LiveMarketPage({super.key});

  @override
  State<LiveMarketPage> createState() => _LiveMarketPageState();
}

class _LiveMarketPageState extends State<LiveMarketPage> {
  bool _isLoading = true;
  String _error = '';
  List<CoinModel> _coins = [];
  List<CoinModel> _filteredCoins = [];
  String _searchQuery = '';
  String _activeTab = 'All'; // All, Trending, Favorites
  final List<String> _favorites = ['BTC', 'ETH']; // Mocked favorites

  @override
  void initState() {
    super.initState();
    _fetchMarketData();
  }

  Future<void> _fetchMarketData() async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    try {
      final coins = await CryptoService.getMarketData();
      if (mounted) {
        setState(() {
          _coins = coins;
          _applyFilters();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error =
              'Failed to load live market data.\nPlease check your connection and try again.';
          _isLoading = false;
        });
      }
    }
  }

  void _applyFilters() {
    setState(() {
      _filteredCoins = _coins.where((coin) {
        final matchesSearch =
            coin.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            coin.symbol.toLowerCase().contains(_searchQuery.toLowerCase());

        bool matchesTab = true;
        if (_activeTab == 'Trending') {
          matchesTab = coin.priceChange24h > 2.0; // Mock trending logic
        } else if (_activeTab == 'Favorites') {
          matchesTab = _favorites.contains(coin.symbol.toUpperCase());
        }

        return matchesSearch && matchesTab;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: _fetchMarketData,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverAppBar(
              backgroundColor: Theme.of(
                context,
              ).scaffoldBackgroundColor.withValues(alpha: 0.9),
              elevation: 0,
              pinned: true,
              centerTitle: true,
              title: const Text(
                'LIVE MARKETS',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2.0,
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildSearchAndFilter()),
            if (_isLoading && _coins.isEmpty)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error.isNotEmpty && _coins.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.redAccent,
                        size: 60,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _error,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _fetchMarketData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Try Again',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final coin = _filteredCoins[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Stack(
                        children: [
                          CoinDetailCard(coin: coin),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: IconButton(
                              icon: Icon(
                                _favorites.contains(coin.symbol.toUpperCase())
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.amber,
                              ),
                              onPressed: () {
                                setState(() {
                                  final sym = coin.symbol.toUpperCase();
                                  if (_favorites.contains(sym)) {
                                    _favorites.remove(sym);
                                  } else {
                                    _favorites.add(sym);
                                  }
                                  _applyFilters();
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  }, childCount: _filteredCoins.length),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Search coins...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: const Color(0xFF1A2238),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (val) {
              _searchQuery = val;
              _applyFilters();
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: ['All', 'Trending', 'Favorites'].map((tab) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(tab),
                  selected: _activeTab == tab,
                  onSelected: (selected) {
                    if (selected) {
                      _activeTab = tab;
                      _applyFilters();
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
