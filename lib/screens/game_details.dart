import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/widgets/delete_confirmation_dialog.dart';
import '../models/game.dart';
import '../providers/games_provider.dart';
import '../providers/sessions_provider.dart';
class GameDetailsScreen extends StatelessWidget {
  final Game game;
  const GameDetailsScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final played = context.watch<SessionsProvider>().playedCount(game.title);
    return Scaffold(
      appBar: AppBar(
        title: Text(game.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => DeleteConfirmationDialog(
                title: 'Delete Game?',
                itemName: game.title,
                onDelete: () {
                  context.read<GamesProvider>().remove(game.id);
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.extension_outlined, size: 60, color: Color(0xFF1565C0)),
          ),
          const SizedBox(height: 16),
          Text(game.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Chip(label: Text(game.genre)),
          const Divider(height: 32),
          _row(Icons.group_outlined, 'Players', '${game.minPlayers}–${game.maxPlayers}'),
          _row(Icons.timer_outlined, 'Duration', '${game.duration} min'),
          _row(Icons.emoji_events_outlined, 'Sessions played', '$played'),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Icon(icon, color: const Color(0xFF1565C0)),
      const SizedBox(width: 12),
      Text(label, style: const TextStyle(color: Colors.grey)),
      const Spacer(),
      Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
    ]),
  );
}