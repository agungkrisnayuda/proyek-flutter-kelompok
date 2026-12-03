import 'event.dart';

class PesertaPresensi {
  final int pendaftaranId;
  final int pesertaId;
  final String nim;
  final String nama;
  final String prodi;
  final bool hadir;

  const PesertaPresensi({
    required this.pendaftaranId,
    required this.pesertaId,
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.hadir,
  });

  factory PesertaPresensi.fromMap(Map<String, dynamic> m) => PesertaPresensi(
        pendaftaranId: (m['pendaftaran_id'] as num).toInt(),
        pesertaId: (m['peserta_id'] as num).toInt(),
        nim: m['nim'] as String,
        nama: m['nama'] as String,
        prodi: m['prodi'] as String,
        hadir: ((m['hadir'] as num?)?.toInt() ?? 0) == 1,
      );
}

class RekapEvent {
  final Event event;
  final int totalPendaftar;
  final int totalHadir;

  const RekapEvent({
    required this.event,
    required this.totalPendaftar,
    required this.totalHadir,
  });

  int get belumHadir => totalPendaftar - totalHadir;

  double get persentaseHadir =>
      totalPendaftar == 0 ? 0 : (totalHadir / totalPendaftar) * 100;

  double get rasioHadir =>
      totalPendaftar == 0 ? 0 : (totalHadir / totalPendaftar).clamp(0.0, 1.0);

  factory RekapEvent.fromMap(Map<String, dynamic> m) => RekapEvent(
        event: Event.fromMap(m),
        totalPendaftar: (m['total_pendaftar'] as num?)?.toInt() ?? 0,
        totalHadir: (m['total_hadir'] as num?)?.toInt() ?? 0,
      );
}

class DashboardRingkasan {
  final int eventAkanDatang;
  final int totalEvent;
  final int totalPeserta;
  final int totalPendaftar;
  final int totalHadir;

  const DashboardRingkasan({
    this.eventAkanDatang = 0,
    this.totalEvent = 0,
    this.totalPeserta = 0,
    this.totalPendaftar = 0,
    this.totalHadir = 0,
  });

  double get persentaseKehadiranRataRata =>
      totalPendaftar == 0 ? 0 : (totalHadir / totalPendaftar) * 100;

  double get rasioKehadiran =>
      totalPendaftar == 0 ? 0 : (totalHadir / totalPendaftar).clamp(0.0, 1.0);
}
