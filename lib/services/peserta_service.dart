import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/peserta.dart';

class PesertaService {
  // ---------- CRUD PESERTA ----------

  static Future<List<Peserta>> getAll({String keyword = ''}) async {
    final db = await DbHelper.instance.database;
    final k = '%${keyword.trim()}%';
    final rows = await db.query(
      'peserta',
      where: 'nama LIKE ? OR nim LIKE ?',
      whereArgs: [k, k],
      orderBy: 'nama ASC',
    );
    return rows.map(Peserta.fromMap).toList();
  }

  /// Mengembalikan null jika berhasil, atau pesan error.
  static Future<String?> tambah(Peserta p) async {
    final db = await DbHelper.instance.database;
    final ada = await db.query('peserta', where: 'nim = ?', whereArgs: [p.nim]);
    if (ada.isNotEmpty) return 'NIM sudah terdaftar';
    await db.insert('peserta', p.toMap());
    return null;
  }

  static Future<String?> ubah(Peserta p) async {
    final db = await DbHelper.instance.database;
    final ada = await db.query(
      'peserta',
      where: 'nim = ? AND id != ?',
      whereArgs: [p.nim, p.id],
    );
    if (ada.isNotEmpty) return 'NIM sudah dipakai peserta lain';
    await db.update('peserta', p.toMap(), where: 'id = ?', whereArgs: [p.id]);
    return null;
  }

  /// Peserta yang sudah terdaftar di event tidak boleh dihapus.
  /// Mengembalikan null jika berhasil, atau pesan alasan penolakan.
  static Future<String?> hapus(int id) async {
    final db = await DbHelper.instance.database;
    final terdaftar = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM pendaftaran WHERE peserta_id = ?',
          [id],
        )) ??
        0;
    if (terdaftar > 0) {
      return 'Peserta tidak bisa dihapus karena sudah terdaftar di $terdaftar '
          'event. Batalkan pendaftaran terlebih dahulu.';
    }
    await db.delete('peserta', where: 'id = ?', whereArgs: [id]);
    return null;
  }

  // ---------- PENDAFTARAN ----------

  static Future<List<Map<String, Object?>>> getEvents() async {
    final db = await DbHelper.instance.database;
    return db.query('event', orderBy: 'tanggal ASC');
  }

  static Future<List<Map<String, Object?>>> getPendaftar(int eventId) async {
    final db = await DbHelper.instance.database;
    return db.rawQuery('''
      SELECT pd.id AS pendaftaran_id, p.nim, p.nama, p.prodi
      FROM pendaftaran pd
      JOIN peserta p ON p.id = pd.peserta_id
      WHERE pd.event_id = ?
      ORDER BY p.nama ASC
    ''', [eventId]);
  }

  /// Mengembalikan null jika berhasil, atau pesan alasan penolakan.
  static Future<String?> daftarkan(int eventId, int pesertaId) async {
    final db = await DbHelper.instance.database;
    return db.transaction<String?>((txn) async {
      final ev = await txn.query('event', where: 'id = ?', whereArgs: [eventId]);
      if (ev.isEmpty) return 'Event tidak ditemukan';
      final kuota = ev.first['kuota'] as int;

      final sudah = await txn.query(
        'pendaftaran',
        where: 'event_id = ? AND peserta_id = ?',
        whereArgs: [eventId, pesertaId],
      );
      if (sudah.isNotEmpty) return 'Peserta sudah terdaftar di event ini';

      final terisi = Sqflite.firstIntValue(await txn.rawQuery(
            'SELECT COUNT(*) FROM pendaftaran WHERE event_id = ?',
            [eventId],
          )) ??
          0;
      if (terisi >= kuota) return 'Kuota event sudah penuh';

      await txn.insert('pendaftaran', {
        'event_id': eventId,
        'peserta_id': pesertaId,
        'hadir': 0,
      });
      return null;
    });
  }

  static Future<void> batalkan(int pendaftaranId) async {
    final db = await DbHelper.instance.database;
    await db.delete('pendaftaran', where: 'id = ?', whereArgs: [pendaftaranId]);
  }
}