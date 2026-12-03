import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/event.dart';

class EventService {
  /// Semua event beserta jumlah pendaftarnya. Bisa dicari lewat nama/lokasi.
  static Future<List<Event>> getAll({String keyword = ''}) async {
    final db = await DbHelper.instance.database;
    final k = '%${keyword.trim()}%';
    final rows = await db.rawQuery('''
      SELECT e.*,
        (SELECT COUNT(*) FROM pendaftaran p WHERE p.event_id = e.id) AS terdaftar
      FROM event e
      WHERE e.nama LIKE ? OR e.lokasi LIKE ?
      ORDER BY e.tanggal ASC, e.jam ASC
    ''', [k, k]);
    return rows.map(Event.fromMap).toList();
  }

  static Future<int> _jumlahPendaftar(DatabaseExecutor db, int eventId) async {
    return Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM pendaftaran WHERE event_id = ?',
          [eventId],
        )) ??
        0;
  }

  /// Mengembalikan null jika berhasil, atau pesan error.
  static Future<String?> tambah(Event e) async {
    final db = await DbHelper.instance.database;
    await db.insert('event', e.toMap());
    return null;
  }

  /// Kuota tidak boleh lebih kecil dari jumlah peserta yang sudah mendaftar.
  static Future<String?> ubah(Event e) async {
    final db = await DbHelper.instance.database;
    final terdaftar = await _jumlahPendaftar(db, e.id!);
    if (e.kuota < terdaftar) {
      return 'Kuota tidak boleh kurang dari jumlah pendaftar saat ini '
          '($terdaftar orang)';
    }
    await db.update('event', e.toMap(), where: 'id = ?', whereArgs: [e.id]);
    return null;
  }

  /// Event yang sudah punya pendaftar tidak boleh dihapus.
  /// Mengembalikan null jika berhasil, atau pesan alasan penolakan.
  static Future<String?> hapus(int id) async {
    final db = await DbHelper.instance.database;
    final terdaftar = await _jumlahPendaftar(db, id);
    if (terdaftar > 0) {
      return 'Event tidak bisa dihapus karena sudah memiliki $terdaftar '
          'pendaftar. Batalkan pendaftaran peserta terlebih dahulu.';
    }
    await db.delete('event', where: 'id = ?', whereArgs: [id]);
    return null;
  }
}
