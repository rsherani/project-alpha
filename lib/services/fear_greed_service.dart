import 'dart:convert';
import 'package:http/http.dart' as http;

class FearGreedData {
  final int value;
  final String classification;
  final DateTime? lastUpdated;

  const FearGreedData({
    required this.value,
    required this.classification,
    required this.lastUpdated,
  });
}

class FearGreedService {
  static Future<int> getFearGreedIndex() async {
    final data = await getFearGreedData();

    return data.value;
  }

  static Future<FearGreedData> getFearGreedData() async {
    final url = Uri.parse("https://api.alternative.me/fng/");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final item = data["data"][0];
      final timestamp = int.tryParse(item["timestamp"]?.toString() ?? "");

      return FearGreedData(
        value: int.parse(item["value"]),
        classification: item["value_classification"]?.toString() ?? "Unknown",
        lastUpdated: timestamp == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(
                timestamp * 1000,
                isUtc: true,
              ),
      );
    }

    throw Exception("Fear & Greed API Failed");
  }
}
