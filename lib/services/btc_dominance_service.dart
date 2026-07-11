import 'dart:convert';
import 'package:http/http.dart' as http;

class BtcDominanceService {

  static Future<double> getDominance() async {

    final url = Uri.parse(
      "https://api.coingecko.com/api/v3/global",
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      return (data["data"]["market_cap_percentage"]["btc"] as num)
          .toDouble();
    }

    throw Exception("BTC Dominance API Failed");
  }
}