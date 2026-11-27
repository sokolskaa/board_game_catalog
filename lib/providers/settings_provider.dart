import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._prefs)
      : lastEmail = _prefs.getString('last_email') ?? '';

  final SharedPreferences _prefs;
  String lastEmail;

  Future<void> saveLastEmail(String email) async {
    lastEmail = email;
    await _prefs.setString('last_email', email);
  }
}