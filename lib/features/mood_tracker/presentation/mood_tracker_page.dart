// lib/features/mood_tracker/presentation/mood_tracker_page.dart

import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../data/mood_repository.dart';
import '../models/mood_entry.dart';
import '../../chatbot/presentation/chatbot_page.dart';

class MoodTrackerPage extends StatefulWidget {
  const MoodTrackerPage({Key? key}) : super(key: key);

  @override
  State<MoodTrackerPage> createState() => _MoodTrackerPageState();
}

class _MoodTrackerPageState extends State<MoodTrackerPage>
    with SingleTickerProviderStateMixin {
  final MoodRepository _repository = MoodRepository();
  List<MoodEntry> _entries = [];
  bool _isLoading = true;
  bool _hasTrackedToday = false;
  String _mostFrequent = '-';
  String _positivePercent = '-';
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _loadData();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final entries = await _repository.getAllEntries();
    final trackedToday = await _repository.hasEntryToday();
    final freq = await _repository.getMostFrequentMoodThisWeek();
    final pct = await _repository.getPositiveMoodPercentageThisWeek();

    setState(() {
      _entries = entries;
      _hasTrackedToday = trackedToday;
      _mostFrequent = freq;
      _positivePercent = pct;
      _isLoading = false;
    });
    _animController.forward(from: 0);
  }

  // GANTI method _addMoodEntry yang lama dengan ini:
  Future<void> _addMoodEntry(
    MoodType mood,
    String note,
    List<String> tags,
  ) async {
    final entry = MoodEntry(
      mood: mood,
      note: note,
      tags: tags,
      createdAt: DateTime.now(),
    );
    await _repository.insertEntry(entry);
    await _loadData();

    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();

    // Mood negatif → tawarkan ke chatbot
    const moodNegatif = ['Cemas', 'Stres', 'Sedih', 'Marah', 'Lelah', 'Bosen'];
    if (moodNegatif.contains(mood.name)) {
      _showTawaranChatbot(mood);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mood "${mood.name}" berhasil dicatat! ${mood.emoji}'),
          backgroundColor: mood.color,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  // TAMBAH 2 method baru ini setelah _addMoodEntry:
  void _showTawaranChatbot(MoodType mood) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(mood.emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text(
              'Mood "${mood.name}" tercatat 💙',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Mau cerita ke Anya?\nAnya bisa bantu analisis kondisi kamu lebih lanjut.',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Nanti aja'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToChatbot(mood.name);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: mood.color,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Yuk, cerita ke Anya!'),
          ),
        ],
      ),
    );
  }

  void _navigateToChatbot(String moodName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatbotPage(moodAwal: moodName),
      ),
    );
  }

  Future<void> _deleteEntry(int id) async {
    await _repository.deleteEntry(id);
    await _loadData();
  }

  void _showMoodDialog(MoodType mood) {
    if (_hasTrackedToday) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Sabar ya, besok bisa catat lagi! 😊'),
          backgroundColor: Colors.orange.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    String note = '';
    List<String> selectedTags = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (_, controller) => Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: ListView(
              controller: controller,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Header mood
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: mood.color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        mood.emoji,
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mood.name,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: mood.color,
                            ),
                          ),
                          Text(
                            mood.description,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Note input
                Text(
                  'Ceritain dikit (opsional) ✍️',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  onChanged: (v) => note = v,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText:
                        'Contoh: ${MoodEntry.exampleNotes[mood.name] ?? "ceritain perasaanmu..."}',
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: Colors.grey.shade200),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: mood.color),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Tags
                Text(
                  'Ini berhubungan sama apa?',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MoodEntry.availableTags.map((tag) {
                    final selected = selectedTags.contains(tag);
                    return GestureDetector(
                      onTap: () => setModalState(() {
                        selected
                            ? selectedTags.remove(tag)
                            : selectedTags.add(tag);
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? mood.color : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '# $tag',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color:
                                selected ? Colors.white : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),

                // Save button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _addMoodEntry(mood, note, selectedTags);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: mood.color,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Simpan Mood',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mood Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMoodGrid(),
                    const SizedBox(height: 20),
                    if (_entries.isNotEmpty) _buildWeeklySummary(),
                    if (_entries.isNotEmpty) const SizedBox(height: 20),
                    _buildHistory(),
                  ],
                ),
              ),
            ),
    );
  }

  // ── Mood Selection Grid ──────────────────────────────────────────────
  Widget _buildMoodGrid() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary.withOpacity(0.07), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.primary.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🌟', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 8),
              Text(
                'Hari ini gimana perasaanmu?',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _hasTrackedToday
                ? '✅ Kamu udah catat mood hari ini. Keren!'
                : 'Pilih yang paling sesuai sama perasaanmu sekarang',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemCount: MoodType.all.length,
            itemBuilder: (_, i) => _buildMoodItem(MoodType.all[i]),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodItem(MoodType mood) {
    final disabled = _hasTrackedToday;
    return GestureDetector(
      onTap: () => _showMoodDialog(mood),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: disabled ? Colors.grey.shade100 : mood.color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                disabled ? Colors.grey.shade200 : mood.color.withOpacity(0.3),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              mood.emoji,
              style: TextStyle(
                fontSize: 24,
                color: disabled ? Colors.grey.shade400 : null,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              mood.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: disabled ? Colors.grey.shade400 : mood.color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Weekly Summary ───────────────────────────────────────────────────
  Widget _buildWeeklySummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withOpacity(0.8),
            AppTheme.secondary.withOpacity(0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '📊 Ringkasan 7 Hari Terakhir',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStat(
                  '${_entries.where((e) {
                    final weekAgo =
                        DateTime.now().subtract(const Duration(days: 7));
                    return e.createdAt.isAfter(weekAgo);
                  }).length}',
                  'Hari tercatat',
                  '📅',
                ),
              ),
              Expanded(
                child: _buildStat(_mostFrequent, 'Mood terbanyak', '💬'),
              ),
              Expanded(child: _buildStat(_positivePercent, 'Rata-rata', '✨')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String value, String label, String icon) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ── History ──────────────────────────────────────────────────────────
  Widget _buildHistory() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Riwayat Mood 📝',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        if (_entries.isEmpty)
          _buildEmptyState()
        else
          ..._entries.map(_buildEntryCard),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      alignment: Alignment.center,
      child: Column(
        children: [
          const Text('😶', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            'Belum ada riwayat mood',
            style: TextStyle(fontSize: 16, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            'Yuk mulai catat perasaanmu hari ini!',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(MoodEntry entry) {
    final timeStr =
        '${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}';
    final now = DateTime.now();
    final isToday = entry.createdAt.year == now.year &&
        entry.createdAt.month == now.month &&
        entry.createdAt.day == now.day;
    final dateStr = isToday
        ? 'Hari ini · $timeStr'
        : '${entry.createdAt.day}/${entry.createdAt.month}/${entry.createdAt.year} · $timeStr';

    return Dismissible(
      key: Key('mood_${entry.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 24),
      ),
      onDismissed: (_) {
        if (entry.id != null) _deleteEntry(entry.id!);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: entry.mood.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  entry.mood.emoji,
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        entry.mood.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: entry.mood.color,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        dateStr,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                  if (entry.note.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      entry.note,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (entry.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: entry.tags
                          .map(
                            (tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '#$tag',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
