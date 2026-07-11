import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static Future<dynamic> get(String url) async {
    final response = await http.get(
      Uri.parse(url),
      headers: {
        "Accept": "application/json",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
      "GET API Error : ${response.statusCode}",
    );
  }

  static Future<dynamic> post(
    String url,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse(url),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 ||
        response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    throw Exception(
      "POST API Error : ${response.statusCode}",
    );
  }
}