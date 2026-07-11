import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/news_model.dart';

class NewsService {
  static const String _url =
      "https://min-api.cryptocompare.com/data/v2/news/?lang=EN";

  static Future<List<NewsModel>> getNews() async {
    final response = await http.get(Uri.parse(_url));

    if (response.statusCode != 200) {
      throw Exception("Failed to load news");
    }

    final json = jsonDecode(response.body);

    final List data = json["Data"];

    return data.map((item) {
      return NewsModel(
        title: item["title"] ?? "",
        description: item["body"] ?? "",
        imageUrl: item["imageurl"] ?? "",
        source: item["source"] ?? "",
        publishedAt: item["published_on"].toString(),
        articleUrl: item["url"] ?? "",
      );
    }).toList();
  }
}