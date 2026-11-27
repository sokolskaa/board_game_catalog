import 'package:flutter/material.dart';
import '../data/sessions_repository.dart';
import '../models/game_session.dart';

class SessionsProvider extends ChangeNotifier {
  SessionsProvider(this._repo);
  final SessionsRepository _repo;

  final List<GameSession> _sessions = [];
  bool isLoading = false;
  String? error;

  List<GameSession> get sessions {
    final list = [..._sessions];
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  int get total => _sessions.length;

  int get thisMonth {
    final now = DateTime.now();
    return _sessions
        .where((s) => s.date.year == now.year && s.date.month == now.month)
        .length;
  }

  int playedCount(String gameTitle) =>
      _sessions.where((s) => s.gameTitle == gameTitle).length;

  List<PlayerStat> playerStats({bool byWins = true, String? currentUserName}) {
    final map = <String, PlayerStat>{};
    for (final s in _sessions) {
      for (final p in s.players) {
        final st = map.putIfAbsent(p, () => PlayerStat(p));
        st.games++;
        if (s.winner == p) st.wins++;
      }
    }

    if (currentUserName != null && currentUserName.trim().isNotEmpty) {
      map.putIfAbsent(
        currentUserName.trim(),
            () => PlayerStat(currentUserName.trim()),
      );
    }

    final list = map.values.toList();
    list.sort((a, b) {
      if (byWins) {
        final cmp = b.wins.compareTo(a.wins);
        return cmp != 0 ? cmp : b.winRate.compareTo(a.winRate);
      } else {
        final cmp = b.games.compareTo(a.games);
        return cmp != 0 ? cmp : b.wins.compareTo(a.wins);
      }
    });
    return list;
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final list = await _repo.getSessions();
      _sessions
        ..clear()
        ..addAll(list);
    } catch (_) {
      error = 'Не вдалося завантажити сесії';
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

  Future<bool> add(GameSession s) =>
      _run(() => _repo.addSession(s), () => _sessions.add(s));

  Future<bool> update(GameSession s) => _run(() => _repo.updateSession(s), () {
    final i = _sessions.indexWhere((e) => e.id == s.id);
    if (i != -1) _sessions[i] = s;
  });

  Future<bool> remove(String id) => _run(
          () => _repo.deleteSession(id), () => _sessions.removeWhere((s) => s.id == id));
}