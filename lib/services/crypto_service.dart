import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/coin_model.dart';

class CryptoService {
  static const String _url =
      "https://api.coingecko.com/api/v3/coins/markets?vs_currency=usd&ids=bitcoin,ethereum,binancecoin,pancakeswap-token&order=market_cap_desc&sparkline=false&price_change_percentage=24h";

  static Future<List<CoinModel>> getMarketData() async {
    final response = await http.get(Uri.parse(_url));

    if (response.statusCode != 200) {
      throw Exception("Unable to load market data");
    }

    final List<dynamic> data = jsonDecode(response.body);

    return data.map((coin) {
      return CoinModel(
        id: coin["id"] ?? "",
        symbol: coin["symbol"] ?? "",
        name: coin["name"] ?? "",
        image: coin["image"] ?? "",
        currentPrice:
            (coin["current_price"] as num?)?.toDouble() ?? 0,
        marketCap:
            (coin["market_cap"] as num?)?.toDouble() ?? 0,
        priceChange24h:
            (coin["price_change_percentage_24h"] as num?)
                    ?.toDouble() ??
                0,
        high24h:
            (coin["high_24h"] as num?)?.toDouble() ?? 0,
        low24h:
            (coin["low_24h"] as num?)?.toDouble() ?? 0,
        lastUpdated: coin["last_updated"] ?? "",
      );
    }).toList();
  }
}