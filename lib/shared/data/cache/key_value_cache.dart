import 'package:practae/shared/utils/logg.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@singleton
class KeyValueCache {
  KeyValueCache(this._prefs, {bool showLogs = true}) : _showLogs = showLogs;

  final SharedPreferences _prefs;
  final bool _showLogs;

  @factoryMethod
  static Future<KeyValueCache> init() async {
    final prefs = await SharedPreferences.getInstance();
    return KeyValueCache(prefs);
  }

  Future<bool> clear() {
    return _prefs.clear();
  }

  Future<bool> setString(String key, String? value) {
    if (_showLogs) {
      appLog.out(
        'KeyValueCache',
        'Setting $key to $value',
      );
    }

    assert(value?.isNotEmpty ?? true, 'Cannot set $key to an null string');
    return value == null ? _prefs.remove(key) : _prefs.setString(key, value);
  }

  Future<bool> setInt(String key, int? value) {
    if (_showLogs) {
      appLog.out(
        'KeyValueCache',
        'Setting $key to $value',
      );
    }

    assert(value != null, 'Cannot set $key to a null int');
    return value == null ? _prefs.remove(key) : _prefs.setInt(key, value);
  }
}
