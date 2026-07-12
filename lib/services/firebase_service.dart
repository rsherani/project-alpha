class FirebaseService {
  static bool _isLoggedIn = false;

  static String _userName = "Guest";
  static String _email = "";

  static bool get isLoggedIn => _isLoggedIn;

  static String get userName => _userName;

  static String get email => _email;

  static Future<void> signIn({
    required String name,
    required String userEmail,
  }) async {
    _isLoggedIn = true;
    _userName = name;
    _email = userEmail;
  }

  static Future<void> signOut() async {
    _isLoggedIn = false;
    _userName = "Guest";
    _email = "";
  }
}
