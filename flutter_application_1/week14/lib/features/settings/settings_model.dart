// ignore: prefer_initializing_formals
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  SettingsModel(this._prefs, {required this._dark, this._city, this._devHost});

  final SharedPreferencesAsync _prefs;
  bool _dark;
  String? _city;
  String? _devHost;
  bool get dark => _dark;
  String? get city => _city;
  String? get devHost => _devHost;

  Future<void> setDark(bool v) async {
    _dark = v;
    notifyListeners();
    await _prefs.setBool('darkMode', v);
  }

  Future<void> setCity(String? c) async {
    _city = c;
    notifyListeners();
    if (c == null) {
      await _prefs.remove('cityFilter');
    } else {
      await _prefs.setString('cityFilter', c);
    }
  }

  Future<void> setDevHost(String? h) async {
    final value = (h == null || h.trim().isEmpty) ? null : h.trim();
    _devHost = value;
    notifyListeners();
    if (value == null) {
      await _prefs.remove('devHost');
    } else {
      await _prefs.setString('devHost', value);
    }
  }
}
