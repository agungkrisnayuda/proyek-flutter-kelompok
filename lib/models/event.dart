class Event {
  final int? id;
  final String nama;
  final DateTime tanggal; // disimpan di database sebagai 'yyyy-MM-dd'
  final String jam; // format 'HH:mm'
  final String lokasi;
  final int kuota;
  final int terdaftar; // jumlah pendaftar (hasil hitung, tidak disimpan)

  Event({
    this.id,
    required this.nama,
    required this.tanggal,
    required this.jam,
    required this.lokasi,
    required this.kuota,
    this.terdaftar = 0,
  });

  /// Event dianggap selesai jika tanggalnya sudah lewat dari hari ini.
  bool get isSelesai {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    return tanggal.isBefore(hariIni);
  }

  bool get penuh => terdaftar >= kuota;

  static String formatTanggalDb(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static const _bulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  static String formatTanggalTampil(DateTime d) =>
      '${d.day} ${_bulan[d.month - 1]} ${d.year}';

  String get tanggalTampil => formatTanggalTampil(tanggal);

  factory Event.fromMap(Map<String, dynamic> m) => Event(
        id: m['id'] as int,
        nama: m['nama'] as String,
        tanggal: DateTime.parse(m['tanggal'] as String),
        jam: m['jam'] as String,
        lokasi: m['lokasi'] as String,
        kuota: m['kuota'] as int,
        terdaftar: (m['terdaftar'] as int?) ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'tanggal': formatTanggalDb(tanggal),
        'jam': jam,
        'lokasi': lokasi,
        'kuota': kuota,
      };
}
