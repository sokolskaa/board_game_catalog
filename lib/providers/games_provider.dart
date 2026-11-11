import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game.dart';

class GamesProvider extends ChangeNotifier {
  GamesProvider(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'games';

  final List<Game> _games = [];
  bool isLoading = false;
  String query = '';
  String category = 'All';

  List<Game> get filtered => _games.where((g) {
    final byCategory = category == 'All' || g.genre == category;
    final byQuery = g.title.toLowerCase().contains(query.toLowerCase());
    return byCategory && byQuery;
  }).toList();

  List<Game> get all => List.unmodifiable(_games);

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600)); // імітація завантаження
    final raw = _prefs.getString(_key);
    _games
      ..clear()
      ..addAll(raw == null
          ? _seed
          : (jsonDecode(raw) as List).map((e) => Game.fromJson(e)).toList());
    isLoading = false;
    notifyListeners();
  }

  Future<void> _save() =>
      _prefs.setString(_key, jsonEncode(_games.map((g) => g.toJson()).toList()));

  void setQuery(String v) { query = v; notifyListeners(); }
  void setCategory(String v) { category = v; notifyListeners(); }

  Future<void> add(Game g) async { _games.add(g); notifyListeners(); await _save(); }

  Future<void> update(Game g) async {
    final i = _games.indexWhere((e) => e.id == g.id);
    if (i != -1) { _games[i] = g; notifyListeners(); await _save(); }
  }

  Future<void> remove(String id) async {
    _games.removeWhere((g) => g.id == id);
    notifyListeners();
    await _save();
  }

  static final _seed = [
    Game(id: '1', title: 'Catan', genre: 'Strategy', minPlayers: 3, maxPlayers: 4, duration: 90),
    Game(id: '2', title: 'Ticket to Ride', genre: 'Family', minPlayers: 2, maxPlayers: 5, duration: 60),
    Game(id: '3', title: 'Pandemic', genre: 'Cooperative', minPlayers: 2, maxPlayers: 4, duration: 75),
    Game(id: '4', title: 'Azul', genre: 'Abstract', minPlayers: 2, maxPlayers: 4, duration: 45),
  ];
}