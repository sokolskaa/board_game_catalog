import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/widgets/delete_confirmation_dialog.dart';
import '../models/game.dart';
import '../providers/games_provider.dart';
import 'game_details.dart';

class CatalogScreen extends StatelessWidget {
  CatalogScreen({Key? key}) : super(key: key);

  final List<String> categories = const ['All', 'Strategy', 'Family', 'Cooperative', 'Abstract'];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GamesProvider>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Game Catalog',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showGameForm(context, null),
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    label: const Text('Add', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),

            // Пошук
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                onChanged: (v) => context.read<GamesProvider>().setQuery(v),
                decoration: InputDecoration(
                  hintText: 'Search games...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  prefixIcon: Icon(Icons.search, color: Colors.grey.shade400, size: 20),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Категорії
            SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final isSelected = provider.category == categories[index];
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(categories[index]),
                      selected: isSelected,
                      onSelected: (_) =>
                          context.read<GamesProvider>().setCategory(categories[index]),
                      selectedColor: const Color(0xFFE3F2FD),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? const Color(0xFF1565C0) : Colors.grey.shade600,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF1565C0) : Colors.grey.shade300,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // Сітка ігор
            Expanded(
              child: Container(
                color: const Color(0xFFF4F8FC),
                child: Builder(
                  builder: (context) {
                    if (provider.isLoading) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final games = provider.filtered;
                    if (games.isEmpty) {
                      return const Center(
                        child: Text('No games found', style: TextStyle(color: Colors.grey)),
                      );
                    }
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.2,
                      ),
                      itemCount: games.length,
                      itemBuilder: (context, i) => _buildGameCard(context, games[i]),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard(BuildContext context, Game game) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => GameDetailsScreen(game: game)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                Container(
                  height: 85,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: const Center(
                    child: Icon(Icons.extension_outlined, size: 30, color: Color(0xFF1565C0)),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: PopupMenuButton<String>(
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.85),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.more_vert, size: 14, color: Colors.black87),
                    ),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _showGameForm(context, game);
                      } else if (value == 'delete') {
                        _showDeleteDialog(context, game);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(children: [
                          Icon(Icons.edit_outlined, size: 18, color: Colors.black87),
                          SizedBox(width: 8),
                          Text('Edit', style: TextStyle(fontSize: 14)),
                        ]),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [
                          Icon(Icons.delete_outline, size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(fontSize: 14, color: Colors.red)),
                        ]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    game.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      game.genre,
                      style: const TextStyle(
                          fontSize: 10, color: Color(0xFF1565C0), fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(game.info, style: TextStyle(color: Colors.grey.shade400, fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // game == null -> створення, game != null -> редагування
  void _showGameForm(BuildContext context, Game? game) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _GameFormModal(game: game),
    );
  }

  void _showDeleteDialog(BuildContext context, Game game) {
    showDialog(
      context: context,
      builder: (_) => DeleteConfirmationDialog(
        title: 'Delete Game?',
        itemName: game.title,
        onDelete: () => context.read<GamesProvider>().remove(game.id),
      ),
    );
  }
}

class _GameFormModal extends StatefulWidget {
  final Game? game;
  const _GameFormModal({this.game});

  @override
  State<_GameFormModal> createState() => _GameFormModalState();
}

class _GameFormModalState extends State<_GameFormModal> {
  late final TextEditingController title =
  TextEditingController(text: widget.game?.title ?? '');
  late final TextEditingController minP =
  TextEditingController(text: widget.game?.minPlayers.toString() ?? '');
  late final TextEditingController maxP =
  TextEditingController(text: widget.game?.maxPlayers.toString() ?? '');
  late final TextEditingController duration =
  TextEditingController(text: widget.game?.duration.toString() ?? '');
  late String? genre = widget.game?.genre;
  String? error;

  bool get isEdit => widget.game != null;

  @override
  void dispose() {
    title.dispose();
    minP.dispose();
    maxP.dispose();
    duration.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final min = int.tryParse(minP.text);
    final max = int.tryParse(maxP.text);
    final dur = int.tryParse(duration.text);

    if (title.text.trim().isEmpty ||
        genre == null ||
        min == null ||
        max == null ||
        dur == null ||
        min > max) {
      setState(() => error = 'Заповніть усі поля коректно (мін. гравців ≤ макс.)');
      return;
    }

    final game = Game(
      id: widget.game?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.text.trim(),
      genre: genre!,
      minPlayers: min,
      maxPlayers: max,
      duration: dur,
    );

    final p = context.read<GamesProvider>();
    final ok = isEdit ? await p.update(game) : await p.add(game);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      setState(() => error = p.error);
    }
  }

  InputDecoration _dec(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
  );

  Widget _label(String t) =>
      Text(t, style: const TextStyle(fontSize: 12, color: Colors.grey));

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isEdit ? 'Edit Game' : 'Add New Game',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, size: 20, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _label('Title'),
            const SizedBox(height: 6),
            TextFormField(controller: title, decoration: _dec('e.g. Catan')),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Min Players'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: minP,
                        keyboardType: TextInputType.number,
                        decoration: _dec('2'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Max Players'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: maxP,
                        keyboardType: TextInputType.number,
                        decoration: _dec('4'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Duration (min)'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: duration,
                        keyboardType: TextInputType.number,
                        decoration: _dec('60'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Genre'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: genre,
                        isExpanded: true,
                        hint: const Text('Select',
                            style: TextStyle(fontSize: 13, color: Colors.grey)),
                        decoration: _dec(''),
                        items: const ['Strategy', 'Family', 'Cooperative', 'Abstract']
                            .map((g) => DropdownMenuItem(
                          value: g,
                          child: Text(g, style: const TextStyle(fontSize: 13)),
                        ))
                            .toList(),
                        onChanged: (v) => setState(() => genre = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: 10),
              Text(error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: Text(
                  isEdit ? 'Save Changes' : 'Add to Catalog',
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}