import 'package:board_game_catalog/models/game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Game buildGame() => Game(
    id: 'g1',
    title: 'Catan',
    genre: 'Strategy',
    minPlayers: 3,
    maxPlayers: 4,
    duration: 90,
  );

  group('Game', () {
    test('конструктор зберігає значення полів', () {
      final game = buildGame();

      expect(game.id, 'g1');
      expect(game.title, 'Catan');
      expect(game.genre, 'Strategy');
      expect(game.minPlayers, 3);
      expect(game.maxPlayers, 4);
      expect(game.duration, 90);
    });

    test('info формує короткий опис', () {
      expect(buildGame().info, '3–4p · ~90m');
    });

    test('toJson повертає всі поля', () {
      expect(buildGame().toJson(), {
        'id': 'g1',
        'title': 'Catan',
        'genre': 'Strategy',
        'minPlayers': 3,
        'maxPlayers': 4,
        'duration': 90,
      });
    });

    test('fromJson створює гру з мапи', () {
      final game = Game.fromJson({
        'id': 'g2',
        'title': 'Carcassonne',
        'genre': 'Tiles',
        'minPlayers': 2,
        'maxPlayers': 5,
        'duration': 45,
      });

      expect(game.id, 'g2');
      expect(game.title, 'Carcassonne');
      expect(game.genre, 'Tiles');
      expect(game.minPlayers, 2);
      expect(game.maxPlayers, 5);
      expect(game.duration, 45);
    });

    test('toJson -> fromJson дає еквівалентний обʼєкт', () {
      final original = buildGame();
      final restored = Game.fromJson(original.toJson());

      expect(restored.toJson(), original.toJson());
    });
  });
}