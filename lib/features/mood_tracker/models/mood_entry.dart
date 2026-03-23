// lib/features/mood_tracker/models/mood_entry.dart

import 'package:flutter/material.dart';

class MoodType {
  final String emoji;
  final String name;
  final Color color;
  final String description;

  const MoodType({
    required this.emoji,
    required this.name,
    required this.color,
    required this.description,
  });

  // Daftar mood yang tersedia — relate buat pelajar SMK
  static const List<MoodType> all = [
    MoodType(
      emoji: '😎',
      name: 'Santai',
      color: Color(0xFF4CAF50),
      description: 'Lagi chill nggak banyak pikiran',
    ),
    MoodType(
      emoji: '🤩',
      name: 'Semangat',
      color: Color(0xFFFF9800),
      description: 'Penuh energi dan motivasi',
    ),
    MoodType(
      emoji: '😊',
      name: 'Senang',
      color: Color(0xFFFFEB3B),
      description: 'Lagi happy dan positif',
    ),
    MoodType(
      emoji: '😌',
      name: 'Tenang',
      color: Color(0xFF2196F3),
      description: 'Perasaan damai dan nyaman',
    ),
    MoodType(
      emoji: '😥',
      name: 'Lelah',
      color: Color(0xFF9C27B0),
      description: 'Capek banget, butuh istirahat',
    ),
    MoodType(
      emoji: '😟',
      name: 'Cemas',
      color: Color(0xFFFF5722),
      description: 'Deg-degan atau khawatir',
    ),
    MoodType(
      emoji: '😔',
      name: 'Sedih',
      color: Color(0xFF607D8B),
      description: 'Sedih atau kecewa',
    ),
    MoodType(
      emoji: '😠',
      name: 'Marah',
      color: Color(0xFFF44336),
      description: 'Kesel atau sebel banget',
    ),
    MoodType(
      emoji: '🤯',
      name: 'Stres',
      color: Color(0xFFE91E63),
      description: 'Banyak tekanan dan pusing',
    ),
    MoodType(
      emoji: '🥱',
      name: 'Bosen',
      color: Color(0xFF9E9E9E),
      description: 'Nggak ada yang seru',
    ),
  ];

  static MoodType fromName(String name) =>
      all.firstWhere((m) => m.name == name, orElse: () => all[0]);
}

class MoodEntry {
  final int? id;
  final MoodType mood;
  final String note;
  final List<String> tags;
  final DateTime createdAt;

  const MoodEntry({
    this.id,
    required this.mood,
    this.note = '',
    this.tags = const [],
    required this.createdAt,
  });

  // Konversi ke Map untuk SQLite
  Map<String, dynamic> toMap() => {
    'id': id,
    'emoji': mood.emoji,
    'mood_name': mood.name,
    'mood_color': mood.color.value,
    'note': note,
    'tags': tags.join(','),
    'created_at': createdAt.toIso8601String(),
  };

  // Buat MoodEntry dari Map SQLite
  factory MoodEntry.fromMap(Map<String, dynamic> map) {
    final moodType = MoodType.fromName(map['mood_name'] as String);
    return MoodEntry(
      id: map['id'] as int?,
      mood: moodType,
      note: (map['note'] as String?) ?? '',
      tags: (map['tags'] as String?)?.isNotEmpty == true
          ? (map['tags'] as String).split(',')
          : [],
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  bool get isToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
  }

  static const List<String> availableTags = [
    'sekolah',
    'teman',
    'keluarga',
    'pacaran',
    'tugas',
    'organisasi',
    'masa-depan',
    'hobi',
  ];

  static const Map<String, String> exampleNotes = {
    'Santai': 'gak banyak tugas, bisa main game',
    'Semangat': 'presentasi di kelas berhasil banget',
    'Senang': 'dapet nilai bagus ulangan matematika',
    'Tenang': 'selesai nyelesaiin semua deadline',
    'Lelah': 'seharian full kegiatan osis',
    'Cemas': 'nunggu hasil tes masuk kampus',
    'Sedih': 'bertengkar sama teman dekat',
    'Marah': 'dikerjain sama teman sekelas',
    'Stres': 'tugas numpuk padahal besok dikumpulin',
    'Bosen': 'liburan panjang gak kemana-mana',
  };
}
