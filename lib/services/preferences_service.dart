class PreferencesService {
  static bool darkMode = true;
  static String language = "English";
  static String currency = "USD";
  static bool notificationsEnabled = true;

  static Future<void> setDarkMode(bool value) async {
    darkMode = value;
  }

  static Future<void> setLanguage(String value) async {
    language = value;
  }

  static Future<void> setCurrency(String value) async {
    currency = value;
  }

  static Future<void> setNotifications(bool value) async {
    notificationsEnabled = value;
  }

  static Map<String, dynamic> toJson() {
    return {
      "darkMode": darkMode,
      "language": language,
      "currency": currency,
      "notifications": notificationsEnabled,
    };
  }

  static void fromJson(Map<String, dynamic> json) {
    darkMode = json["darkMode"] ?? true;
    language = json["language"] ?? "English";
    currency = json["currency"] ?? "USD";
    notificationsEnabled = json["notifications"] ?? true;
  }
}
