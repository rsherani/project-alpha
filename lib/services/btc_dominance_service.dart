import 'dart:convert';
import 'package:http/http.dart' as http;

class GlobalMarketData {
  final double btcDominance;
  final double? marketCapChange24hUsd;
  final DateTime checkedAt;

  const GlobalMarketData({
    required this.btcDominance,
    required this.marketCapChange24hUsd,
    required this.checkedAt,
  });
}

class BtcDominanceService {
  static Future<double> getDominance() async {
    final data = await getGlobalMarketData();

    return data.btcDominance;
  }

  static Future<GlobalMarketData> getGlobalMarketData() async {
    final url = Uri.parse("https://api.coingecko.com/api/v3/global");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      return GlobalMarketData(
        btcDominance: (data["data"]["market_cap_percentage"]["btc"] as num)
            .toDouble(),
        marketCapChange24hUsd:
            (data["data"]["market_cap_change_percentage_24h_usd"] as num?)
                ?.toDouble(),
        checkedAt: DateTime.now().toUtc(),
      );
    }

    throw Exception("BTC Dominance API Failed");
  }
}
