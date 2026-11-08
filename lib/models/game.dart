class Game {
  final String id;
  final String title;
  final String genre;
  final int minPlayers;
  final int maxPlayers;
  final int duration;

  Game({
    required this.id,
    required this.title,
    required this.genre,
    required this.minPlayers,
    required this.maxPlayers,
    required this.duration,
  });

  String get info => '$minPlayers–${maxPlayers}p · ~${duration}m';

  Map<String, dynamic> toJson() => {
    'id': id, 'title': title, 'genre': genre,
    'minPlayers': minPlayers, 'maxPlayers': maxPlayers, 'duration': duration,
  };

  factory Game.fromJson(Map<String, dynamic> j) => Game(
    id: j['id'], title: j['title'], genre: j['genre'],
    minPlayers: j['minPlayers'], maxPlayers: j['maxPlayers'], duration: j['duration'],
  );
}