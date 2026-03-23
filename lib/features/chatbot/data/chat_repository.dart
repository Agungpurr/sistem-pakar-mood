// lib/features/chatbot/data/chat_repository.dart
import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../models/chat_message.dart';
import '../models/expert_system.dart';

class ChatRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // ── State sesi diagnosis ─────────────────────────────────────────────
  List<Gejala> _gejalaSession = [];
  int _currentGejalaIndex = 0;
  bool _sessionActive = false;
  String _moodAwal = '';

  bool get isSessionActive => _sessionActive;
  bool get sessionComplete => _currentGejalaIndex >= _gejalaSession.length;

  // ── Pertanyaan saat ini (dengan hitung mundur) ───────────────────────
  String? get pertanyaanSekarang {
    if (!_sessionActive || sessionComplete) return null;
    final g = _gejalaSession[_currentGejalaIndex];
    final sudahDijawab = _gejalaSession.where((x) => x.cfUser > 0.0).length;
    final total = _gejalaSession.length;
    final sisanya = total - sudahDijawab;
    return 'Pertanyaan ($sisanya tersisa):\n\n'
        '${g.pertanyaan}\n\n'
        'Jawab: tidak / mungkin / kadang / sering / selalu';
  }

  // ── Mulai sesi baru dari keyword ─────────────────────────────────────
  void startSession() {
    _gejalaSession = KnowledgeBase.daftarGejala
        .map((g) => Gejala(kode: g.kode, pertanyaan: g.pertanyaan))
        .toList();
    _currentGejalaIndex = 0;
    _sessionActive = true;
    _moodAwal = '';
  }

  // ── Mulai sesi dari mood yang dipilih di Mood Tracker ────────────────
  String startSessionFromMood(String moodName) {
    _gejalaSession = KnowledgeBase.daftarGejala
        .map((g) => Gejala(kode: g.kode, pertanyaan: g.pertanyaan))
        .toList();
    _currentGejalaIndex = 0;
    _sessionActive = true;
    _moodAwal = moodName;

    // Pre-fill gejala dari mood yang dipilih
    final mapping = ExpertSystem.moodToGejala[moodName] ?? {};
    for (final entry in mapping.entries) {
      final idx = _gejalaSession.indexWhere((g) => g.kode == entry.key);
      if (idx != -1) _gejalaSession[idx].cfUser = entry.value;
    }

    // Skip langsung ke gejala yang belum diisi
    _skipKeGejalaBerikutnya();

    final gejalaTerisi = mapping.length;
    final lanjutan = pertanyaanSekarang ?? _generateHasilDiagnosis();

    return 'Aku lihat kamu lagi ngerasa $moodName hari ini. '
        'Makasih udah mau cerita ya 💙\n\n'
        'Biar aku bisa bantu lebih baik, '
        'aku akan tanya beberapa hal lagi.\n'
        '$gejalaTerisi gejala sudah aku catat dari mood kamu tadi.\n\n'
        '$lanjutan';
  }

  // ── Reset sesi ───────────────────────────────────────────────────────
  void resetSession() {
    _gejalaSession = [];
    _currentGejalaIndex = 0;
    _sessionActive = false;
    _moodAwal = '';
  }

  // ── Skip gejala yang sudah terisi (dari pre-fill mood) ───────────────
  void _skipKeGejalaBerikutnya() {
    while (_currentGejalaIndex < _gejalaSession.length &&
        _gejalaSession[_currentGejalaIndex].cfUser > 0.0) {
      _currentGejalaIndex++;
    }
  }

  // ── Proses jawaban user ──────────────────────────────────────────────
  String prosesJawaban(String jawaban) {
    if (!_sessionActive || sessionComplete) {
      return 'Sesi belum dimulai. Ketik "mulai diagnosa" untuk memulai.';
    }

    final validJawaban = ['tidak', 'mungkin', 'kadang', 'sering', 'selalu'];
    if (!validJawaban.contains(jawaban.toLowerCase().trim())) {
      return 'Maaf, jawaban tidak dikenali 😊\n\n'
          'Silakan jawab dengan salah satu:\n'
          '• tidak\n• mungkin\n• kadang\n• sering\n• selalu';
    }

    final cfUser = ExpertSystem.jawabankeCF(jawaban.toLowerCase().trim());
    _gejalaSession[_currentGejalaIndex].cfUser = cfUser;
    _currentGejalaIndex++;

    // Skip gejala yang sudah diisi dari mood awal
    _skipKeGejalaBerikutnya();

    if (sessionComplete) return _generateHasilDiagnosis();
    return pertanyaanSekarang ?? _generateHasilDiagnosis();
  }

  // ── Generate hasil diagnosis ─────────────────────────────────────────
  String _generateHasilDiagnosis() {
    final hasil = ExpertSystem.diagnosa(_gejalaSession);
    _sessionActive = false;

    if (hasil.isEmpty) {
      return 'Analisis selesai. Kondisi kamu tampaknya baik-baik saja! 🌟\n\n'
          'Ketik "mulai diagnosa" untuk memulai ulang.';
    }

    final utama = hasil.first;
    final buffer = StringBuffer();

    buffer.writeln('🔍 HASIL DIAGNOSIS SISTEM PAKAR\n');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━');
    if (_moodAwal.isNotEmpty) {
      buffer.writeln('😶 Mood awal: $_moodAwal');
    }
    buffer.writeln('📋 Diagnosa Utama:');
    buffer.writeln('   ${utama.gangguan.nama}');
    buffer.writeln('   Nilai CF: ${utama.persentase} (${utama.tingkat})');
    buffer.writeln('');
    buffer.writeln('📖 Deskripsi:');
    buffer.writeln('   ${utama.gangguan.deskripsi}');
    buffer.writeln('');

    if (hasil.length > 1) {
      buffer.writeln('📊 Kemungkinan lain:');
      for (int i = 1; i < hasil.length && i < 3; i++) {
        buffer
            .writeln('   • ${hasil[i].gangguan.nama}: ${hasil[i].persentase}');
      }
      buffer.writeln('');
    }

    buffer.writeln('💡 Rekomendasi:');
    buffer.writeln('   ${utama.gangguan.rekomendasi}');
    buffer.writeln('');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('⚠️ Hasil ini bukan pengganti diagnosis profesional.');
    buffer.writeln('Ketik "mulai diagnosa" untuk memulai ulang.');

    return buffer.toString();
  }

  // ── Respons utama chatbot ────────────────────────────────────────────
  String generateBotResponse(String userMessage) {
    final msg = userMessage.toLowerCase().trim();

    // Jika sesi aktif → proses sebagai jawaban gejala
    if (_sessionActive) {
      return prosesJawaban(userMessage);
    }

    // Trigger mulai sesi diagnosis
    if (_contains(msg, [
      'mulai diagnosa',
      'diagnosa',
      'cek kondisi',
      'periksa',
      'tes mood',
      'tes kondisi',
    ])) {
      startSession();
      return 'Baik, aku akan membantu menganalisis kondisi emosionalmu 🧠\n\n'
          'Sistem akan mengajukan ${KnowledgeBase.daftarGejala.length} pertanyaan. '
          'Jawab sejujurnya ya — tidak ada jawaban benar atau salah.\n\n'
          '${pertanyaanSekarang ?? ''}';
    }

    // Fallback keyword
    if (_contains(msg, ['stres', 'stress', 'burnout', 'tekanan'])) {
      return 'Kedengarannya kamu sedang berat ya. 💙\n\n'
          'Mau aku bantu analisis kondisi emosionalmu?\n'
          'Ketik "mulai diagnosa" untuk memulai.';
    }

    if (_contains(msg, ['sedih', 'nangis', 'galau', 'down'])) {
      return 'Perasaanmu valid. Kamu nggak sendirian. 💙\n\n'
          'Ketik "mulai diagnosa" kalau mau kita cek kondisimu lebih detail.';
    }

    if (_contains(msg, ['halo', 'hai', 'hi', 'hello'])) {
      return 'Halo! Saya Anya, konselor digitalmu. 👋\n\n'
          'Saya bisa membantu:\n'
          '• 🔍 Analisis kondisi emosional (FC + CF)\n'
          '• 💬 Diskusi perasaan & masalah sehari-hari\n'
          '• 💡 Tips mengelola stres & kecemasan\n\n'
          'Ketik "mulai diagnosa" untuk memulai!';
    }

    return 'Saya di sini untuk mendengarkan. 😊\n\n'
        'Ketik "mulai diagnosa" untuk cek kondisi emosionalmu secara ilmiah!';
  }

  bool _contains(String message, List<String> keywords) =>
      keywords.any((k) => message.contains(k));

  // ── Database operations ──────────────────────────────────────────────
  Future<List<ChatMessage>> getAllMessages() async {
    final db = await _dbHelper.database;
    final maps = await db.query('chat_messages', orderBy: 'created_at ASC');
    return maps.map(ChatMessage.fromMap).toList();
  }

  Future<int> insertMessage(ChatMessage message) async {
    final db = await _dbHelper.database;
    return db.insert(
      'chat_messages',
      message.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> clearHistory() async {
    final db = await _dbHelper.database;
    return db.delete('chat_messages');
  }
}
