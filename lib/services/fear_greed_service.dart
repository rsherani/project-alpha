import 'dart:convert';
import 'package:http/http.dart' as http;

class FearGreedService {
  static Future<int> getFearGreedIndex() async {
    final url = Uri.parse("https://api.alternative.me/fng/");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return int.parse(
        data["data"][0]["value"],
      );
    }

    throw Exception("Fear & Greed API Failed");
  }
}