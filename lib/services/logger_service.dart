import 'package:flutter/foundation.dart';

class LoggerService {
  LoggerService._();

  static bool enabled = kDebugMode;

  static void info(String message) {
    if (!enabled) return;
    debugPrint("[INFO] $message");
  }

  static void warning(String message) {
    if (!enabled) return;
    debugPrint("[WARNING] $message");
  }

  static void error(String message) {
    if (!enabled) return;
    debugPrint("[ERROR] $message");
  }

  static void success(String message) {
    if (!enabled) return;
    debugPrint("[SUCCESS] $message");
  }

  static void api(
    String method,
    String url,
  ) {
    if (!enabled) return;
    debugPrint("[API] $method : $url");
  }

  static void exception(
    Object error, [
    StackTrace? stackTrace,
  ]) {
    if (!enabled) return;
    debugPrint("[EXCEPTION] $error");
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }
}