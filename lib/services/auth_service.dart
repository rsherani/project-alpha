class AuthService {
  static bool _loggedIn = false;

  static String _name = "Guest";

  static String _email = "";

  static bool get isLoggedIn => _loggedIn;

  static String get name => _name;

  static String get email => _email;

  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    _loggedIn = true;
    _name = "Mohammed Rafeek";
    _email = email;
    return true;
  }

  static Future<void> logout() async {
    _loggedIn = false;
    _name = "Guest";
    _email = "";
  }
}
