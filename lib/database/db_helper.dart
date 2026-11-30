import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  static Database? _db;

  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'event_kampus.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            username TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE event (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            tanggal TEXT NOT NULL,
            jam TEXT NOT NULL,
            lokasi TEXT NOT NULL,
            kuota INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE peserta (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nim TEXT NOT NULL UNIQUE,
            nama TEXT NOT NULL,
            prodi TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE pendaftaran (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            event_id INTEGER NOT NULL,
            peserta_id INTEGER NOT NULL,
            hadir INTEGER NOT NULL DEFAULT 0,
            UNIQUE (event_id, peserta_id),
            FOREIGN KEY (event_id) REFERENCES event (id) ON DELETE CASCADE,
            FOREIGN KEY (peserta_id) REFERENCES peserta (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }
}