import 'dart:async';
import 'dart:io';

class NetworkService {
  static Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(
        const Duration(seconds: 5),
      );

      return result.isNotEmpty &&
          result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> waitForConnection({
    int retry = 5,
  }) async {
    for (int i = 0; i < retry; i++) {
      if (await hasInternet()) {
        return true;
      }

      await Future.delayed(
        const Duration(seconds: 2),
      );
    }

    return false;
  }
}