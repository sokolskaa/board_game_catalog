import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_session.dart';

class SessionsProvider extends ChangeNotifier {
  SessionsProvider(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'sessions';

  final List<GameSession> _sessions = [];
  bool isLoading = false;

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
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 600));
    final raw = _prefs.getString(_key);
    _sessions
      ..clear()
      ..addAll(raw == null
          ? _seed
          : (jsonDecode(raw) as List)
          .map((e) => GameSession.fromJson(e))
          .toList());
    isLoading = false;
    notifyListeners();
  }

  Future<void> _save() =>
      _prefs.setString(_key, jsonEncode(_sessions.map((s) => s.toJson()).toList()));

  Future<void> add(GameSession s) async {
    _sessions.add(s);
    notifyListeners();
    await _save();
  }

  Future<void> update(GameSession s) async {
    final i = _sessions.indexWhere((e) => e.id == s.id);
    if (i != -1) {
      _sessions[i] = s;
      notifyListeners();
      await _save();
    }
  }

  Future<void> remove(String id) async {
    _sessions.removeWhere((s) => s.id == id);
    notifyListeners();
    await _save();
  }

  static final _seed = [
    GameSession(
      id: '1',
      gameTitle: 'Ticket to Ride',
      date: DateTime(2026, 9, 14),
      duration: 65,
      players: ['Anastasiia', 'Jamie K.', 'Sam R.'],
      winner: 'Jamie K.',
    ),
    GameSession(
      id: '2',
      gameTitle: 'Catan',
      date: DateTime(2026, 9, 17),
      duration: 95,
      players: ['Anastasiia', 'Jamie K.', 'Sam R.', 'Riley P.'],
      winner: 'Anastasiia',
    ),
    GameSession(
      id: '3',
      gameTitle: 'Azul',
      date: DateTime(2026, 9, 5),
      duration: 50,
      players: ['Anastasiia', 'Riley P.'],
      winner: 'Anastasiia',
    ),
  ];
}