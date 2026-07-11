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
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadNews();
  }

  Future<void> loadNews({
    bool showLoader = true,
  }) async {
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
        loading = false;
        errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loading = false;
        errorMessage =
            "Could not load crypto news. Please try again.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        title: const Text("Crypto News"),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return _buildMessageState(
        icon: Icons.wifi_off,
        title: "Unable to load news",
        message: errorMessage!,
      );
    }

    if (news.isEmpty) {
      return _buildMessageState(
        icon: Icons.article_outlined,
        title: "No news available",
        message: "Pull down or tap retry to check again.",
      );
    }

    return RefreshIndicator(
      onRefresh: () => loadNews(showLoader: false),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: news.length,
        itemBuilder: (context, index) {
          return NewsCard(
            news: news[index],
          );
        },
      ),
    );
  }

  Widget _buildMessageState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return RefreshIndicator(
      onRefresh: () => loadNews(showLoader: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.18,
          ),
          Card(
            color: const Color(0xFF1A2238),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    icon,
                    color: Colors.blueAccent,
                    size: 44,
                  ),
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
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      height: 1.4,
                    ),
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
      ),
    );
  }
}
