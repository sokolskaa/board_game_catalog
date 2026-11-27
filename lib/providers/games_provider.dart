import 'package:flutter/material.dart';
import '../data/games_repository.dart';
import '../models/game.dart';

class GamesProvider extends ChangeNotifier {
  GamesProvider(this._repo);
  final GamesRepository _repo;

  final List<Game> _games = [];
  bool isLoading = false;
  String? error;
  String query = '';
  String category = 'All';

  List<Game> get filtered => _games.where((g) {
    final byCategory = category == 'All' || g.genre == category;
    final byQuery = g.title.toLowerCase().contains(query.toLowerCase());
    return byCategory && byQuery;
  }).toList();

  List<Game> get all => List.unmodifiable(_games);

  void setQuery(String v) { query = v; notifyListeners(); }
  void setCategory(String v) { category = v; notifyListeners(); }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final list = await _repo.getGames();
      _games
        ..clear()
        ..addAll(list);
    } catch (_) {
      error = 'Не вдалося завантажити ігри';
    }
    isLoading = false;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action, void Function() apply) async {
    error = null;
    try {
      await action();
      apply();
      notifyListeners();
      return true;
    } catch (_) {
      error = 'Не вдалося зберегти зміни';
      notifyListeners();
      return false;
    }
  }

  Future<bool> add(Game g) => _run(() => _repo.addGame(g), () => _games.add(g));

  Future<bool> update(Game g) => _run(() => _repo.updateGame(g), () {
    final i = _games.indexWhere((e) => e.id == g.id);
    if (i != -1) _games[i] = g;
  });

  Future<bool> remove(String id) =>
      _run(() => _repo.deleteGame(id), () => _games.removeWhere((g) => g.id == id));
}