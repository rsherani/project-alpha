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

  @override
  void initState() {
    super.initState();
    loadNews();
  }

  Future<void> loadNews() async {
    try {
      final result = await NewsService.getNews();

      if (!mounted) return;

      setState(() {
        news = result;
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
        title: const Text("Crypto News"),
        centerTitle: true,
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : RefreshIndicator(
              onRefresh: loadNews,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: news.length,
                itemBuilder: (context, index) {
                  return NewsCard(
                    news: news[index],
                  );
                },
              ),
            ),
    );
  }
}