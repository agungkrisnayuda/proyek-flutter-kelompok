import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';

class AuthService {
  static const _kUserId = 'user_id';
  static const _kUserNama = 'user_nama';

  static String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  /// Mengembalikan null jika berhasil, atau pesan error jika gagal.
  static Future<String?> register({
    required String nama,
    required String username,
    required String password,
  }) async {
    final db = await DbHelper.instance.database;
    final uname = username.trim().toLowerCase();

    final existing =
        await db.query('users', where: 'username = ?', whereArgs: [uname]);
    if (existing.isNotEmpty) return 'Username sudah dipakai';

    await db.insert('users', {
      'nama': nama.trim(),
      'username': uname,
      'password': _hash(password),
    });
    return null;
  }

  static Future<bool> login(String username, String password) async {
    final db = await DbHelper.instance.database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username.trim().toLowerCase(), _hash(password)],
    );
    if (result.isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kUserId, result.first['id'] as int);
    await prefs.setString(_kUserNama, result.first['nama'] as String);
    return true;
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_kUserId);
  }

  static Future<String?> currentName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kUserNama);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kUserId);
    await prefs.remove(_kUserNama);
  }
}