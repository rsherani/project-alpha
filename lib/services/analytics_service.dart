class AnalyticsService {
  static final List<Map<String, dynamic>> _events = [];

  static void logEvent(
    String name, {
    Map<String, dynamic>? parameters,
  }) {
    _events.add({
      "name": name,
      "parameters": parameters ?? {},
      "time": DateTime.now().toIso8601String(),
    });
  }

  static List<Map<String, dynamic>> get events =>
      List.unmodifiable(_events);

  static int get totalEvents => _events.length;

  static void clear() {
    _events.clear();
  }

  static Map<String, dynamic> summary() {
    return {
      "totalEvents": totalEvents,
      "lastEvent":
          _events.isEmpty ? null : _events.last,
    };
  }
}