class GameSession {
  final String id;
  final String gameTitle;
  final DateTime date;
  final int duration;
  final List<String> players;
  final String winner;
  final String scores;

  GameSession({
    required this.id,
    required this.gameTitle,
    required this.date,
    required this.duration,
    required this.players,
    required this.winner,
    this.scores = '',
  });

  static const _months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
  String get dateText => '${_months[date.month - 1]} ${date.day}, ${date.year}';
  String get dateDuration => '$dateText · ${duration}m';

  Map<String, dynamic> toJson() => {
    'id': id, 'gameTitle': gameTitle, 'date': date.toIso8601String(),
    'duration': duration, 'players': players, 'winner': winner, 'scores': scores,
  };

  factory GameSession.fromJson(Map<String, dynamic> j) => GameSession(
    id: j['id'], gameTitle: j['gameTitle'], date: DateTime.parse(j['date']),
    duration: j['duration'], players: List<String>.from(j['players']),
    winner: j['winner'], scores: j['scores'] ?? '',
  );
}

class PlayerStat {
  final String name;
  int wins = 0;
  int games = 0;
  PlayerStat(this.name);
  double get winRate => games == 0 ? 0 : wins / games;
}