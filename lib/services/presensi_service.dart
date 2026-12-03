import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/event.dart';
import '../models/presensi.dart';

class PresensiService {
  /// Mengambil seluruh event beserta rekap jumlah pendaftar dan peserta hadir.
  static Future<List<RekapEvent>> getRekapEvents({String keyword = ''}) async {
    final db = await DbHelper.instance.database;
    final k = '%${keyword.trim()}%';
    final rows = await db.rawQuery('''
      SELECT e.*,
        COUNT(pd.id) AS terdaftar,
        COUNT(pd.id) AS total_pendaftar,
        COALESCE(SUM(pd.hadir), 0) AS total_hadir
      FROM event e
      LEFT JOIN pendaftaran pd ON pd.event_id = e.id
      WHERE e.nama LIKE ? OR e.lokasi LIKE ?
      GROUP BY e.id
      ORDER BY e.tanggal ASC, e.jam ASC
    ''', [k, k]);
    return rows.map(RekapEvent.fromMap).toList();
  }

  /// Mengambil daftar peserta yang terdaftar di event beserta status hadirnya.
  static Future<List<PesertaPresensi>> getPesertaByEvent(
    int eventId, {
    String keyword = '',
  }) async {
    final db = await DbHelper.instance.database;
    final k = '%${keyword.trim()}%';
    final rows = await db.rawQuery('''
      SELECT pd.id AS pendaftaran_id,
        p.id AS peserta_id,
        p.nim,
        p.nama,
        p.prodi,
        pd.hadir
      FROM pendaftaran pd
      JOIN peserta p ON p.id = pd.peserta_id
      WHERE pd.event_id = ? AND (p.nama LIKE ? OR p.nim LIKE ?)
      ORDER BY p.nama ASC
    ''', [eventId, k, k]);
    return rows.map(PesertaPresensi.fromMap).toList();
  }

  /// Memperbarui status kehadiran peserta pada pendaftaran tertentu.
  static Future<void> setKehadiran(int pendaftaranId, bool hadir) async {
    final db = await DbHelper.instance.database;
    await db.update(
      'pendaftaran',
      {'hadir': hadir ? 1 : 0},
      where: 'id = ?',
      whereArgs: [pendaftaranId],
    );
  }

  /// Ringkasan metrik utama untuk halaman Dashboard.
  static Future<DashboardRingkasan> getDashboardRingkasan() async {
    final db = await DbHelper.instance.database;
    final hariIni = Event.formatTanggalDb(DateTime.now());

    final totalEvent = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM event'),
        ) ??
        0;
    final eventAkanDatang = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM event WHERE tanggal >= ?',
            [hariIni],
          ),
        ) ??
        0;
    final totalPeserta = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM peserta'),
        ) ??
        0;
    final rekapRow = (await db.rawQuery('''
      SELECT COUNT(*) AS total_pendaftar,
        COALESCE(SUM(hadir), 0) AS total_hadir
      FROM pendaftaran
    ''')).first;

    return DashboardRingkasan(
      eventAkanDatang: eventAkanDatang,
      totalEvent: totalEvent,
      totalPeserta: totalPeserta,
      totalPendaftar: (rekapRow['total_pendaftar'] as num?)?.toInt() ?? 0,
      totalHadir: (rekapRow['total_hadir'] as num?)?.toInt() ?? 0,
    );
  }
}
