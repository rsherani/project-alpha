import 'package:flutter/material.dart';
import '../models/news_model.dart';
import '../services/news_service.dart';
import '../widgets/news_card.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  List<NewsModel> news = [];
  List<NewsModel> filteredNews = [];
  bool loading = true;
  String? errorMessage;
  String _searchQuery = "";
  String _selectedCategory = "All";

  final List<String> _categories = [
    "All",
    "Bitcoin",
    "Ethereum",
    "Altcoins",
    "DeFi",
    "Regulation",
  ];

  @override
  void initState() {
    super.initState();
    loadNews();
  }

  Future<void> loadNews({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        loading = true;
        errorMessage = null;
      });
    }

    try {
      final result = await NewsService.getNews();
      if (!mounted) return;
      setState(() {
        news = result;
        _applyFilters();
        loading = false;
        errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        errorMessage = "Could not load crypto news. Please try again.";
      });
    }
  }

  void _applyFilters() {
    setState(() {
      filteredNews = news.where((item) {
        final matchesSearch =
            item.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            item.description.toLowerCase().contains(_searchQuery.toLowerCase());
        final matchesCategory =
            _selectedCategory == "All" ||
            item.title.toLowerCase().contains(
              _selectedCategory.toLowerCase(),
            ) ||
            item.description.toLowerCase().contains(
              _selectedCategory.toLowerCase(),
            );
        return matchesSearch && matchesCategory;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(title: const Text("Crypto News"), centerTitle: true),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          Expanded(child: _buildBody()),
        ],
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
              hintText: 'Search news, AI summaries...',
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
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _selectedCategory == cat,
                    onSelected: (selected) {
                      if (selected) {
                        _selectedCategory = cat;
                        _applyFilters();
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (errorMessage != null) {
      return _buildMessageState(
        icon: Icons.wifi_off,
        title: "Unable to load news",
        message: errorMessage!,
      );
    }
    if (filteredNews.isEmpty) {
      return _buildMessageState(
        icon: Icons.article_outlined,
        title: "No news available",
        message: "Try a different search or category.",
      );
    }

    return RefreshIndicator(
      onRefresh: () => loadNews(showLoader: false),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filteredNews.length,
        itemBuilder: (context, index) {
          return NewsCard(news: filteredNews[index]);
        },
      ),
    );
  }

  Widget _buildMessageState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(height: MediaQuery.of(context).size.height * 0.1),
        Card(
          color: const Color(0xFF1A2238),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(icon, color: Colors.blueAccent, size: 44),
                const SizedBox(height: 16),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: loadNews,
                  icon: const Icon(Icons.refresh),
                  label: const Text("Retry"),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
