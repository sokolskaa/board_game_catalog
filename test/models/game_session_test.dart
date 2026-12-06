import 'package:board_game_catalog/models/game_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final date = DateTime(2026, 3, 20);

  GameSession buildSession() => GameSession(
    id: 's1',
    gameTitle: 'Catan',
    date: date,
    duration: 75,
    players: ['Anna', 'Bohdan'],
    winner: 'Anna',
    scores: '10:8',
  );

  group('GameSession', () {
    test('scores за замовчуванням порожній рядок', () {
      final session = GameSession(
        id: 's2',
        gameTitle: 'Uno',
        date: date,
        duration: 20,
        players: ['A'],
        winner: 'A',
      );

      expect(session.scores, '');
    });

    test('dateText форматує дату', () {
      expect(buildSession().dateText, 'Mar 20, 2026');
    });

    test('dateText коректно працює для січня і грудня', () {
      final jan = GameSession(
        id: 'a', gameTitle: 'X', date: DateTime(2026, 1, 5),
        duration: 1, players: [], winner: '',
      );
      final dec = GameSession(
        id: 'b', gameTitle: 'X', date: DateTime(2026, 12, 31),
        duration: 1, players: [], winner: '',
      );

      expect(jan.dateText, 'Jan 5, 2026');
      expect(dec.dateText, 'Dec 31, 2026');
    });

    test('dateDuration обʼєднує дату і тривалість', () {
      expect(buildSession().dateDuration, 'Mar 20, 2026 · 75m');
    });

    test('toJson записує дату у форматі ISO 8601', () {
      final json = buildSession().toJson();

      expect(json['date'], date.toIso8601String());
      expect(json['players'], ['Anna', 'Bohdan']);
      expect(json['winner'], 'Anna');
      expect(json['scores'], '10:8');
    });

    test('fromJson відновлює сесію', () {
      final session = GameSession.fromJson({
        'id': 's3',
        'gameTitle': 'Chess',
        'date': '2026-05-01T00:00:00.000',
        'duration': 30,
        'players': ['X', 'Y'],
        'winner': 'Y',
      });

      expect(session.id, 's3');
      expect(session.date, DateTime(2026, 5, 1));
      expect(session.players, ['X', 'Y']);
      expect(session.scores, '');
    });

    test('toJson -> fromJson дає еквівалентний обʼєкт', () {
      final original = buildSession();
      final restored = GameSession.fromJson(original.toJson());

      expect(restored.toJson(), original.toJson());
    });
  });

  group('PlayerStat', () {
    test('початкові значення нульові', () {
      final stat = PlayerStat('Anna');

      expect(stat.name, 'Anna');
      expect(stat.wins, 0);
      expect(stat.games, 0);
    });

    test('winRate дорівнює 0, якщо ігор не було', () {
      expect(PlayerStat('Anna').winRate, 0);
    });

    test('winRate рахується як частка перемог', () {
      final stat = PlayerStat('Anna')
        ..games = 4
        ..wins = 3;

      expect(stat.winRate, 0.75);
    });
  });
}