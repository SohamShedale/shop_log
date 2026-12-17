import 'package:shared_preferences/shared_preferences.dart';

final class PreferencesService {
  PreferencesService(this._preferences);

  final SharedPreferencesAsync _preferences;

  /// Returns null for a missing key. A present value must be a string.
  Future<String?> readString(String key) async {
    final stored = await _preferences.getAll(allowList: {key});
    if (!stored.containsKey(key)) return null;
    final value = stored[key];
    if (value is! String) {
      throw FormatException('Expected a string preference for $key.');
    }
    return value;
  }

  /// Creates or replaces the value for this key.
  Future<void> writeString(String key, String value) =>
      _preferences.setString(key, value);

  Future<void> remove(String key) => _preferences.remove(key);
}
