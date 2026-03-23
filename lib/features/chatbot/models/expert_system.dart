// lib/features/chatbot/models/expert_system.dart
// Referensi: Maulana dkk (2025), Diana (2022), JATI ITN (2025)

// ── GEJALA (Fakta yang dikumpulkan dari user) ──────────────────────────
class Gejala {
  final String kode;
  final String pertanyaan;
  double cfUser; // diisi saat user menjawab (0.0 – 1.0)

  Gejala({
    required this.kode,
    required this.pertanyaan,
    this.cfUser = 0.0,
  });
}

// ── GANGGUAN (Hipotesis / kesimpulan) ─────────────────────────────────
class Gangguan {
  final String kode;
  final String nama;
  final String deskripsi;
  final String rekomendasi;

  const Gangguan({
    required this.kode,
    required this.nama,
    required this.deskripsi,
    required this.rekomendasi,
  });
}

// ── RULE (IF gejala THEN gangguan, dengan CF pakar) ───────────────────
// CF pakar diperoleh dari wawancara pakar psikologi
// Referensi: JEKIN (2025) — 26 gejala, 8 gangguan
class Rule {
  final String kodeGangguan;
  final List<String> kodeGejala; // AND semantics (forward chaining)
  final double cfPakar; // bobot pakar: 0.0 – 1.0

  const Rule({
    required this.kodeGangguan,
    required this.kodeGejala,
    required this.cfPakar,
  });
}

// ── HASIL DIAGNOSIS ───────────────────────────────────────────────────
class HasilDiagnosis {
  final Gangguan gangguan;
  final double cfAkhir; // CF kombinasi akhir
  final String tingkat; // Rendah / Sedang / Tinggi
  final List<String> gejalaTerpenuhi;

  const HasilDiagnosis({
    required this.gangguan,
    required this.cfAkhir,
    required this.tingkat,
    required this.gejalaTerpenuhi,
  });

  String get persentase => '${(cfAkhir * 100).toStringAsFixed(0)}%';
}

// ── KNOWLEDGE BASE ────────────────────────────────────────────────────
class KnowledgeBase {
  // Daftar gejala — diambil dari referensi JEKIN (2025) & Komputa Unikom (2023)
  static final List<Gejala> daftarGejala = [
    Gejala(
        kode: 'G01',
        pertanyaan:
            'Apakah kamu sering sulit tidur atau tidur terlalu banyak?'),
    Gejala(
        kode: 'G02',
        pertanyaan:
            'Apakah kamu mudah marah atau tersinggung akhir-akhir ini?'),
    Gejala(
        kode: 'G03',
        pertanyaan:
            'Apakah kamu sering merasa lelah meskipun sudah cukup istirahat?'),
    Gejala(
        kode: 'G04',
        pertanyaan:
            'Apakah kamu sulit berkonsentrasi atau fokus saat belajar/bekerja?'),
    Gejala(
        kode: 'G05',
        pertanyaan:
            'Apakah nafsu makanmu berubah drastis (berkurang atau bertambah)?'),
    Gejala(
        kode: 'G06',
        pertanyaan:
            'Apakah kamu sering merasa khawatir berlebihan tanpa alasan jelas?'),
    Gejala(
        kode: 'G07',
        pertanyaan:
            'Apakah kamu merasakan jantung berdebar-debar tanpa sebab fisik?'),
    Gejala(
        kode: 'G08',
        pertanyaan:
            'Apakah kamu menghindari aktivitas sosial yang biasa kamu nikmati?'),
    Gejala(
        kode: 'G09',
        pertanyaan:
            'Apakah kamu sering merasa sedih atau hampa tanpa alasan jelas?'),
    Gejala(
        kode: 'G10',
        pertanyaan:
            'Apakah kamu merasa tidak berharga atau menyalahkan diri sendiri?'),
    Gejala(
        kode: 'G11',
        pertanyaan:
            'Apakah kamu merasa pikiran berputar-putar dan sulit berhenti?'),
    Gejala(
        kode: 'G12',
        pertanyaan:
            'Apakah kamu merasa tertekan oleh tuntutan dari sekolah/keluarga?'),
    Gejala(
        kode: 'G13',
        pertanyaan:
            'Apakah kamu merasa tidak punya semangat untuk melakukan apapun?'),
    Gejala(
        kode: 'G14',
        pertanyaan:
            'Apakah kamu sering sakit kepala atau keluhan fisik tanpa sebab medis?'),
    Gejala(
        kode: 'G15',
        pertanyaan:
            'Apakah kamu merasa masa depanmu terasa suram atau tidak ada harapan?'),
  ];

  // Daftar gangguan
  static const List<Gangguan> daftarGangguan = [
    Gangguan(
      kode: 'D01',
      nama: 'Stres',
      deskripsi:
          'Kondisi tekanan mental akibat tuntutan yang melebihi kapasitas diri.',
      rekomendasi:
          'Coba teknik relaksasi seperti napas dalam (4-7-8), atur jadwal istirahat, '
          'dan kurangi beban dengan membagi tugas menjadi bagian kecil. '
          'Cerita ke orang terpercaya juga sangat membantu.',
    ),
    Gangguan(
      kode: 'D02',
      nama: 'Kecemasan',
      deskripsi:
          'Rasa khawatir berlebihan yang mengganggu aktivitas sehari-hari.',
      rekomendasi:
          'Gunakan teknik grounding 5-4-3-2-1, tulis kekhawatiranmu di jurnal, '
          'dan tantang pikiran negatif dengan bukti nyata. '
          'Jika berlanjut lebih dari 2 minggu, konsultasi ke psikolog sangat dianjurkan.',
    ),
    Gangguan(
      kode: 'D03',
      nama: 'Depresi Ringan',
      deskripsi:
          'Perasaan sedih berkepanjangan yang mempengaruhi fungsi sehari-hari.',
      rekomendasi:
          'Jaga rutinitas harian, lakukan aktivitas fisik ringan, dan jangan menyendiri. '
          'Sangat disarankan untuk berbicara dengan konselor atau psikolog profesional. '
          'Kamu tidak harus melalui ini sendirian.',
    ),
    Gangguan(
      kode: 'D04',
      nama: 'Kelelahan Emosional',
      deskripsi:
          'Kondisi habisnya energi emosional akibat tekanan berkepanjangan.',
      rekomendasi:
          'Prioritaskan istirahat berkualitas, tetapkan batasan dari hal-hal yang menguras energi, '
          'dan lakukan aktivitas yang kamu sukai. Istirahat bukan kelemahan.',
    ),
    Gangguan(
      kode: 'D05',
      nama: 'Kondisi Normal',
      deskripsi:
          'Kondisi emosional dalam batas normal, tidak ditemukan gangguan signifikan.',
      rekomendasi: 'Kondisi kamu baik-baik saja! Pertahankan gaya hidup sehat, '
          'tetap jaga komunikasi dengan orang-orang di sekitarmu, '
          'dan jangan ragu cerita kalau ada yang mengganjal.',
    ),
  ];

  // Rule base — CF pakar dari wawancara ahli psikologi
  // Referensi: Maulana dkk (2025), JATI ITN (2025)
  static const List<Rule> rules = [
    // Stres
    Rule(kodeGangguan: 'D01', kodeGejala: ['G01', 'G02', 'G12'], cfPakar: 0.8),
    Rule(kodeGangguan: 'D01', kodeGejala: ['G03', 'G04', 'G12'], cfPakar: 0.7),
    Rule(kodeGangguan: 'D01', kodeGejala: ['G11', 'G14'], cfPakar: 0.6),

    // Kecemasan
    Rule(kodeGangguan: 'D02', kodeGejala: ['G06', 'G07', 'G11'], cfPakar: 0.9),
    Rule(kodeGangguan: 'D02', kodeGejala: ['G01', 'G06', 'G04'], cfPakar: 0.8),
    Rule(kodeGangguan: 'D02', kodeGejala: ['G07', 'G14'], cfPakar: 0.6),

    // Depresi Ringan
    Rule(kodeGangguan: 'D03', kodeGejala: ['G09', 'G10', 'G15'], cfPakar: 0.9),
    Rule(kodeGangguan: 'D03', kodeGejala: ['G08', 'G09', 'G13'], cfPakar: 0.8),
    Rule(kodeGangguan: 'D03', kodeGejala: ['G05', 'G10'], cfPakar: 0.6),

    // Kelelahan Emosional
    Rule(kodeGangguan: 'D04', kodeGejala: ['G03', 'G08', 'G13'], cfPakar: 0.8),
    Rule(kodeGangguan: 'D04', kodeGejala: ['G05', 'G03', 'G04'], cfPakar: 0.7),
    Rule(kodeGangguan: 'D04', kodeGejala: ['G13', 'G09'], cfPakar: 0.6),
  ];
}

// ── MESIN INFERENSI FC + CF ───────────────────────────────────────────
// Referensi utama: Diana (2022) — kombinasi FC dan CF pada remaja Android
class ExpertSystem {
  // Konversi jawaban user ke nilai CF
  // Skala: Veldasari dkk (2022)
  static double jawabankeCF(String jawaban) {
    switch (jawaban) {
      case 'tidak':
        return 0.0;
      case 'mungkin':
        return 0.2;
      case 'kadang':
        return 0.4;
      case 'sering':
        return 0.6;
      case 'sangat_sering':
        return 0.8;
      case 'selalu':
        return 1.0;
      default:
        return 0.0;
    }
  }

  // Hitung CF kombinasi dua rule (formula CF combine)
  // CF(H,E1∧E2) = CF(H,E1) + CF(H,E2) × (1 - CF(H,E1))
  static double kombinasiCF(double cf1, double cf2) {
    if (cf1 >= 0 && cf2 >= 0) {
      return cf1 + cf2 * (1 - cf1);
    } else if (cf1 < 0 && cf2 < 0) {
      return cf1 + cf2 * (1 + cf1);
    } else {
      return (cf1 + cf2) /
          (1 - [cf1.abs(), cf2.abs()].reduce((a, b) => a < b ? a : b));
    }
  }

  static Map<String, Map<String, double>> moodToGejala = {
    'Cemas': {'G06': 0.8, 'G07': 0.6},
    'Stres': {'G12': 0.8, 'G02': 0.6},
    'Sedih': {'G09': 0.8, 'G13': 0.6},
    'Marah': {'G02': 0.8, 'G11': 0.6},
    'Lelah': {'G03': 0.8, 'G13': 0.6},
    'Bosen': {'G13': 0.6, 'G08': 0.4},
    'Senang': {},
    'Santai': {},
    'Semangat': {},
    'Tenang': {},
  };

  // Forward Chaining: cocokkan fakta ke rule → hasilkan hipotesis aktif
  static List<Rule> forwardChaining(List<Gejala> gejalaAktif) {
    final kodeAktif =
        gejalaAktif.where((g) => g.cfUser > 0).map((g) => g.kode).toSet();

    // Rule terpenuhi jika SEMUA gejala dalam rule ada di fakta aktif
    return KnowledgeBase.rules
        .where((r) => r.kodeGejala.every((k) => kodeAktif.contains(k)))
        .toList();
  }

  // Certainty Factor: hitung CF akhir per gangguan
  static Map<String, double> hitungCF(
    List<Rule> ruleTerpenuhi,
    List<Gejala> semuaGejala,
  ) {
    final cfPerGangguan = <String, double>{};

    for (final rule in ruleTerpenuhi) {
      // CF kombinasi gejala dalam satu rule (AND = MIN)
      double cfGejalaKombinasi = rule.kodeGejala.map((kode) {
        final gejala = semuaGejala.firstWhere((g) => g.kode == kode);
        return gejala.cfUser;
      }).reduce((a, b) => a < b ? a : b); // AND = nilai minimum

      // CF rule = CF pakar × CF user (kombinasi)
      final cfRule = rule.cfPakar * cfGejalaKombinasi;

      // Gabungkan CF jika sudah ada untuk gangguan yang sama
      if (cfPerGangguan.containsKey(rule.kodeGangguan)) {
        cfPerGangguan[rule.kodeGangguan] = kombinasiCF(
          cfPerGangguan[rule.kodeGangguan]!,
          cfRule,
        );
      } else {
        cfPerGangguan[rule.kodeGangguan] = cfRule;
      }
    }

    return cfPerGangguan;
  }

  // Tentukan tingkat keparahan dari nilai CF
  static String tingkatKeparahan(double cf) {
    if (cf >= 0.7) return 'Tinggi';
    if (cf >= 0.4) return 'Sedang';
    return 'Rendah';
  }

  // Fungsi utama: jalankan inferensi penuh
  static List<HasilDiagnosis> diagnosa(List<Gejala> gejala) {
    // Step 1 — Forward Chaining: cari rule yang terpenuhi
    final ruleTerpenuhi = forwardChaining(gejala);

    if (ruleTerpenuhi.isEmpty) {
      // Tidak ada rule terpenuhi → kondisi normal
      final normal =
          KnowledgeBase.daftarGangguan.firstWhere((g) => g.kode == 'D05');
      return [
        HasilDiagnosis(
          gangguan: normal,
          cfAkhir: 0.0,
          tingkat: 'Rendah',
          gejalaTerpenuhi: [],
        ),
      ];
    }

    // Step 2 — Certainty Factor: hitung CF per gangguan
    final cfMap = hitungCF(ruleTerpenuhi, gejala);

    // Step 3 — Susun hasil, urutkan dari CF tertinggi
    final hasil = cfMap.entries.map((entry) {
      final gangguan =
          KnowledgeBase.daftarGangguan.firstWhere((g) => g.kode == entry.key);

      final gejalaTerpenuhi = ruleTerpenuhi
          .where((r) => r.kodeGangguan == entry.key)
          .expand((r) => r.kodeGejala)
          .toSet()
          .map((kode) => gejala.firstWhere((g) => g.kode == kode).pertanyaan)
          .toList();

      return HasilDiagnosis(
        gangguan: gangguan,
        cfAkhir: entry.value.clamp(0.0, 1.0),
        tingkat: tingkatKeparahan(entry.value),
        gejalaTerpenuhi: gejalaTerpenuhi,
      );
    }).toList()
      ..sort((a, b) => b.cfAkhir.compareTo(a.cfAkhir));

    return hasil;
  }
}
