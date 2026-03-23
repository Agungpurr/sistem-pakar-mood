// lib/features/mood_tracker/data/mood_repository.dart

import 'package:sqflite/sqflite.dart';
import '../../../core/database/database_helper.dart';
import '../models/mood_entry.dart';

class MoodRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Ambil semua mood entries (diurutkan terbaru)
  Future<List<MoodEntry>> getAllEntries() async {
    final db = await _dbHelper.database;
    final maps = await db.query('mood_entries', orderBy: 'created_at DESC');
    return maps.map(MoodEntry.fromMap).toList();
  }

  // Ambil entries dalam 7 hari terakhir
  Future<List<MoodEntry>> getWeeklyEntries() async {
    final db = await _dbHelper.database;
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    final maps = await db.query(
      'mood_entries',
      where: 'created_at >= ?',
      whereArgs: [weekAgo.toIso8601String()],
      orderBy: 'created_at DESC',
    );
    return maps.map(MoodEntry.fromMap).toList();
  }

  // Cek apakah sudah ada entry hari ini
  Future<bool> hasEntryToday() async {
    final db = await _dbHelper.database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.query(
      'mood_entries',
      where: 'created_at >= ? AND created_at < ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      limit: 1,
    );
    return result.isNotEmpty;
  }

  // Insert mood entry baru
  Future<int> insertEntry(MoodEntry entry) async {
    final db = await _dbHelper.database;
    return db.insert(
      'mood_entries',
      entry.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Hapus entry berdasarkan ID
  Future<int> deleteEntry(int id) async {
    final db = await _dbHelper.database;
    return db.delete('mood_entries', where: 'id = ?', whereArgs: [id]);
  }

  // Hapus semua entries (untuk reset / testing)
  Future<int> deleteAllEntries() async {
    final db = await _dbHelper.database;
    return db.delete('mood_entries');
  }

  // Statistik: mood paling sering minggu ini
  Future<String> getMostFrequentMoodThisWeek() async {
    final entries = await getWeeklyEntries();
    if (entries.isEmpty) return '-';
    final freq = <String, int>{};
    for (final e in entries) {
      freq[e.mood.name] = (freq[e.mood.name] ?? 0) + 1;
    }
    return freq.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  // Statistik: persentase mood positif minggu ini
  Future<String> getPositiveMoodPercentageThisWeek() async {
    final entries = await getWeeklyEntries();
    if (entries.isEmpty) return '-';
    const positives = {'Santai', 'Semangat', 'Senang', 'Tenang'};
    final positiveCount = entries
        .where((e) => positives.contains(e.mood.name))
        .length;
    final pct = (positiveCount / entries.length * 100).round();
    return '$pct% Positif';
  }
}
