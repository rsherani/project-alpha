class CacheService {
  static final Map<String, dynamic> _cache = {};

  static void set(
    String key,
    dynamic value,
  ) {
    _cache[key] = value;
  }

  static T? get<T>(String key) {
    return _cache[key] as T?;
  }

  static bool contains(String key) {
    return _cache.containsKey(key);
  }

  static void remove(String key) {
    _cache.remove(key);
  }

  static void clear() {
    _cache.clear();
  }

  static int get size => _cache.length;

  static Map<String, dynamic> get all => _cache;
}