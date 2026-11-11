import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs)
      : notificationsEnabled = _prefs.getBool('notifications') ?? true,
        lastEmail = _prefs.getString('last_email') ?? '';

  final SharedPreferences _prefs;
  bool notificationsEnabled;
  String lastEmail;

  Future<void> setNotifications(bool v) async {
    notificationsEnabled = v;
    notifyListeners();
    await _prefs.setBool('notifications', v);
  }

  Future<void> saveLastEmail(String email) async {
    lastEmail = email;
    await _prefs.setString('last_email', email);
  }
}