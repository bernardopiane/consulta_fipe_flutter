import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class FipeCache {
  final SharedPreferences _prefs;
  static const String _prefix = 'fipe_cache:';

  FipeCache(this._prefs);

  String get _currentVersion {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}';
  }

  String? get(String key) {
    final raw = _prefs.getString('$_prefix$key');
    if (raw == null) return null;

    try {
      final entry = jsonDecode(raw) as Map<String, dynamic>;
      if (entry['v'] != _currentVersion) {
        _prefs.remove('$_prefix$key');
        return null;
      }
      return entry['d'] as String;
    } catch (_) {
      _prefs.remove('$_prefix$key');
      return null;
    }
  }

  void set(String key, String data) {
    _prefs.setString(
      '$_prefix$key',
      jsonEncode({'v': _currentVersion, 'd': data}),
    );
  }
}
