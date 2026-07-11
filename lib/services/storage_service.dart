import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final Map<String, dynamic> _data = {};
  static SharedPreferences? _preferences;
  static Future<void>? _initializeFuture;

  static Future<void> initialize() {
    _initializeFuture ??= _loadPreferences();
    return _initializeFuture!;
  }

  static Future<void> _loadPreferences() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static Future<void> save(String key, dynamic value) async {
    _data[key] = value;
    await initialize();
    await _preferences?.setString(key, jsonEncode(value));
  }

  static T? read<T>(String key) {
    if (_data.containsKey(key)) {
      return _data[key] as T?;
    }

    final encodedValue = _preferences?.getString(key);
    if (encodedValue == null) {
      return null;
    }

    final decodedValue = jsonDecode(encodedValue);
    _data[key] = decodedValue;
    return decodedValue as T?;
  }

  static Future<T?> readAsync<T>(String key) async {
    await initialize();
    return read<T>(key);
  }

  static Future<void> remove(String key) async {
    _data.remove(key);
    await initialize();
    await _preferences?.remove(key);
  }

  static Future<void> clear() async {
    _data.clear();
    await initialize();
    await _preferences?.clear();
  }

  static bool contains(String key) {
    return _data.containsKey(key) || (_preferences?.containsKey(key) ?? false);
  }

  static Map<String, dynamic> get allData => Map.unmodifiable(_data);
}
