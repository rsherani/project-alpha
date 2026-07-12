import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class NewsService {
  static const List<String> _feedUrls = [
    "https://cointelegraph.com/rss",
    "https://www.coindesk.com/arc/outboundfeeds/rss/",
    "https://decrypt.co/feed",
  ];

  static Future<List<NewsModel>> getNews() async {
    Object? lastError;

    for (final feedUrl in _feedUrls) {
      try {
        final news = await _getNewsFromFeed(feedUrl);

        if (news.isNotEmpty) {
          return news;
        }
      } catch (error) {
        lastError = error;
      }
    }

    throw Exception(
      lastError == null
          ? "No crypto news available right now"
          : "Unable to load crypto news",
    );
  }

  static Future<List<NewsModel>> _getNewsFromFeed(String feedUrl) async {
    final uri = Uri.https("api.rss2json.com", "/v1/api.json", {
      "rss_url": feedUrl,
    });

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception("News source failed");
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic> ||
        decoded["status"] != "ok" ||
        decoded["items"] is! List) {
      throw Exception("News source returned invalid data");
    }

    final feed = decoded["feed"];
    final String source = feed is Map<String, dynamic>
        ? feed["title"]?.toString() ?? "Crypto News"
        : "Crypto News";

    final items = decoded["items"] as List;

    return items
        .whereType<Map<String, dynamic>>()
        .map((item) {
          final imageUrl = _imageUrl(item);
          return NewsModel(
            title: item["title"]?.toString() ?? "",
            description: _cleanDescription(
              item["description"]?.toString() ?? "",
            ),
            imageUrl: imageUrl,
            source: source,
            publishedAt: item["pubDate"]?.toString() ?? "",
            articleUrl: item["link"]?.toString() ?? "",
          );
        })
        .where((item) {
          return item.title.isNotEmpty && item.description.isNotEmpty;
        })
        .toList();
  }

  static String _imageUrl(Map<String, dynamic> item) {
    final thumbnail = item["thumbnail"]?.toString() ?? "";

    if (thumbnail.isNotEmpty) {
      return thumbnail;
    }

    final enclosure = item["enclosure"];

    if (enclosure is Map<String, dynamic>) {
      return enclosure["link"]?.toString() ?? "";
    }

    return "";
  }

  static String _cleanDescription(String value) {
    return value
        .replaceAll(RegExp(r"<[^>]*>"), " ")
        .replaceAll("&nbsp;", " ")
        .replaceAll("&amp;", "&")
        .replaceAll("&quot;", "\"")
        .replaceAll("&#39;", "'")
        .replaceAll(RegExp(r"\s+"), " ")
        .trim();
  }
}
