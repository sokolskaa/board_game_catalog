import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/widgets/delete_confirmation_dialog.dart';
import '../models/game_session.dart';
import '../providers/games_provider.dart';
import '../providers/sessions_provider.dart';

class SessionsScreen extends StatefulWidget {
  final bool autoOpenLogModal;

  const SessionsScreen({Key? key, this.autoOpenLogModal = false}) : super(key: key);

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.autoOpenLogModal) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showSessionForm(context, null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SessionsProvider>();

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
                  const Text('Sessions',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  ElevatedButton.icon(
                    onPressed: () => _showSessionForm(context, null),
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    label: const Text('Log', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                color: const Color(0xFFF4F8FC),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        children: [
                          Expanded(child: _statBox('${provider.total}', 'Total')),
                          const SizedBox(width: 12),
                          Expanded(child: _statBox('${provider.thisMonth}', 'This Month')),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Logged Sessions',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: provider.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : provider.sessions.isEmpty
                          ? const Center(
                          child: Text('No sessions logged yet.',
                              style: TextStyle(color: Colors.grey)))
                          : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: provider.sessions.length,
                        itemBuilder: (context, index) =>
                            _buildSessionCard(context, provider.sessions[index]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1565C0))),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, GameSession session) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.emoji_events_outlined,
                color: Color(0xFF1565C0), size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(session.gameTitle,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 12, color: Colors.grey.shade400),
                    const SizedBox(width: 4),
                    Text(session.dateDuration,
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: session.players
                      .map((p) => Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(p,
                        style: TextStyle(
                            fontSize: 10, color: Colors.grey.shade700)),
                  ))
                      .toList(),
                ),
                const SizedBox(height: 8),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 11),
                    children: [
                      TextSpan(
                          text: 'Winner: ',
                          style: TextStyle(color: Colors.grey.shade500)),
                      TextSpan(
                        text: session.winner,
                        style: const TextStyle(
                            color: Colors.orange, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              InkWell(
                onTap: () => _showSessionForm(context, session),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.edit_outlined,
                      color: Color(0xFF1565C0), size: 16),
                ),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _showDeleteDialog(context, session),
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(Icons.delete_outline, color: Colors.red, size: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSessionForm(BuildContext context, GameSession? session) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SessionFormModal(session: session),
    );
  }

  void _showDeleteDialog(BuildContext context, GameSession session) {
    showDialog(
      context: context,
      builder: (_) => DeleteConfirmationDialog(
        title: 'Delete Session?',
        itemName: session.gameTitle,
        onDelete: () => context.read<SessionsProvider>().remove(session.id),
      ),
    );
  }
}

class _SessionFormModal extends StatefulWidget {
  final GameSession? session;
  const _SessionFormModal({this.session});

  @override
  State<_SessionFormModal> createState() => _SessionFormModalState();
}

class _SessionFormModalState extends State<_SessionFormModal> {
  static const allAvailablePlayers = [
    'Alex M.',
    'Jamie K.',
    'Sam R.',
    'Riley P.',
    'Casey L.',
    'Cordf D.',
    'Dam R.',
    'Jordan T.',
    'Taylor S.',
  ];

  late final String _currentUserName;
  late String? selectedTitle;
  late String? selectedWinner;
  late List<String> selectedPlayers;
  late DateTime selectedDate;

  late final TextEditingController dateCtrl;
  late final TextEditingController durationCtrl;
  late final TextEditingController scoresCtrl;

  bool isPickerOpen = false;
  String searchQuery = '';
  String? error;

  bool get isEdit => widget.session != null;

  String _fmt(DateTime d) => '${d.day}.${d.month}.${d.year}';

  @override
  void initState() {
    super.initState();
    final rawName = FirebaseAuth.instance.currentUser?.displayName?.trim();
    _currentUserName = (rawName != null && rawName.isNotEmpty) ? rawName : 'User';

    selectedTitle = widget.session?.gameTitle;
    selectedWinner = widget.session?.winner;
    selectedDate = widget.session?.date ?? DateTime.now();

    // Поточний користувач завжди присутній у списку учасників сесії
    final initialPlayers = List<String>.from(widget.session?.players ?? []);
    if (!initialPlayers.contains(_currentUserName)) {
      initialPlayers.insert(0, _currentUserName);
    }
    selectedPlayers = initialPlayers;

    dateCtrl = TextEditingController(text: _fmt(selectedDate));
    durationCtrl =
        TextEditingController(text: widget.session?.duration.toString() ?? '');
    scoresCtrl = TextEditingController(text: widget.session?.scores ?? '');
  }

  @override
  void dispose() {
    dateCtrl.dispose();
    durationCtrl.dispose();
    scoresCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final dur = int.tryParse(durationCtrl.text);
    if (selectedTitle == null ||
        dur == null ||
        selectedPlayers.length < 2 ||
        selectedWinner == null) {
      setState(() => error = 'Заповніть усі поля та оберіть мінімум 2 гравців');
      return;
    }

    // Гарантуємо, що поточний користувач точно записаний у гравцях
    final finalPlayers = List<String>.from(selectedPlayers);
    if (!finalPlayers.contains(_currentUserName)) {
      finalPlayers.insert(0, _currentUserName);
    }

    final s = GameSession(
      id: widget.session?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      gameTitle: selectedTitle!,
      date: selectedDate,
      duration: dur,
      players: finalPlayers,
      winner: selectedWinner!,
      scores: scoresCtrl.text.trim(),
    );
    final p = context.read<SessionsProvider>();
    isEdit ? p.update(s) : p.add(s);
    Navigator.pop(context);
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
    final gameTitles = context.read<GamesProvider>().all.map((g) => g.title).toList();
    if (selectedTitle != null && !gameTitles.contains(selectedTitle)) {
      gameTitles.add(selectedTitle!);
    }

    // Інші гравці (поточний користувач вже доданий автоматично)
    final otherAvailablePlayers =
    allAvailablePlayers.where((p) => p != _currentUserName).toList();

    final filteredPlayers = otherAvailablePlayers
        .where((p) => p.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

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
                Text(isEdit ? 'Edit Session' : 'Log Session',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, size: 20, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _label('Game'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: selectedTitle,
              hint: Text('Select game',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
              decoration: _dec(''),
              items: gameTitles
                  .map((t) => DropdownMenuItem(
                  value: t, child: Text(t, style: const TextStyle(fontSize: 13))))
                  .toList(),
              onChanged: (v) => setState(() => selectedTitle = v),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Date'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: dateCtrl,
                        readOnly: true,
                        decoration: _dec('Select date'),
                        onTap: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (d != null) {
                            setState(() {
                              selectedDate = d;
                              dateCtrl.text = _fmt(d);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Duration (min)'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: durationCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _dec('60'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _label('Players'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ...selectedPlayers.map((p) {
                  final isMe = p == _currentUserName;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isMe
                          ? const Color(0xFF1565C0).withOpacity(0.12)
                          : const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isMe ? const Color(0xFF1565C0) : Colors.blue.shade200,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isMe ? '$p (You)' : p,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF1565C0),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (!isMe) ...[
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => setState(() {
                              selectedPlayers.remove(p);
                              if (selectedWinner == p) selectedWinner = null;
                            }),
                            child: const Icon(Icons.close,
                                size: 14, color: Color(0xFF1565C0)),
                          ),
                        ],
                      ],
                    ),
                  );
                }),
                InkWell(
                  onTap: () => setState(() => isPickerOpen = !isPickerOpen),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isPickerOpen ? const Color(0xFF1565C0) : Colors.blue.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPickerOpen ? Icons.close : Icons.add,
                      color: isPickerOpen ? Colors.white : const Color(0xFF1565C0),
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
            if (isPickerOpen) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFF1565C0).withOpacity(0.3), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      onChanged: (v) => setState(() => searchQuery = v),
                      decoration: InputDecoration(
                        hintText: 'Search player...',
                        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                        prefixIcon:
                        Icon(Icons.search, size: 18, color: Colors.blue.shade700),
                        isDense: true,
                        contentPadding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        fillColor: const Color(0xFFF8FAFC),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 130),
                      child: SingleChildScrollView(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: filteredPlayers.map((player) {
                            final isSelected = selectedPlayers.contains(player);
                            return ChoiceChip(
                              label: Text(player),
                              selected: isSelected,
                              onSelected: (checked) => setState(() {
                                if (checked) {
                                  selectedPlayers.add(player);
                                } else {
                                  selectedPlayers.remove(player);
                                  if (selectedWinner == player) selectedWinner = null;
                                }
                              }),
                              selectedColor: const Color(0xFF1565C0),
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                color: isSelected ? Colors.white : Colors.grey.shade800,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected
                                      ? const Color(0xFF1565C0)
                                      : Colors.grey.shade300,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            _label('Scores'),
            const SizedBox(height: 6),
            TextFormField(
              controller: scoresCtrl,
              decoration: _dec('e.g. $_currentUserName: 12, Jamie: 9..'),
            ),
            const SizedBox(height: 12),
            _label('Winner'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: selectedPlayers.contains(selectedWinner) ? selectedWinner : null,
              hint: Text('— Select winner —',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade400)),
              decoration: _dec(''),
              items: selectedPlayers
                  .map((p) => DropdownMenuItem(
                value: p,
                child: Text(
                  p == _currentUserName ? '$p (You)' : p,
                  style: const TextStyle(fontSize: 13),
                ),
              ))
                  .toList(),
              onChanged: (v) => setState(() => selectedWinner = v),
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
                  isEdit ? 'Save Changes' : 'Log Session',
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