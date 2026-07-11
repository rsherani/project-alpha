class NotificationService {
  static final List<String> _notifications = [];

  static List<String> get notifications =>
      List.unmodifiable(_notifications);

  static void add(String message) {
    _notifications.insert(0, message);
  }

  static void remove(int index) {
    if (index >= 0 && index < _notifications.length) {
      _notifications.removeAt(index);
    }
  }

  static void clear() {
    _notifications.clear();
  }

  static int get count => _notifications.length;

  static bool get hasNotification =>
      _notifications.isNotEmpty;
}