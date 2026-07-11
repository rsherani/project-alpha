class StorageService {
  static final Map<String, dynamic> _data = {};

  static Future<void> save(
    String key,
    dynamic value,
  ) async {
    _data[key] = value;
  }

  static T? read<T>(String key) {
    return _data[key] as T?;
  }

  static Future<void> remove(String key) async {
    _data.remove(key);
  }

  static Future<void> clear() async {
    _data.clear();
  }

  static bool contains(String key) {
    return _data.containsKey(key);
  }

  static Map<String, dynamic> get allData => _data;
}