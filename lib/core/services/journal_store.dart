import 'dart:convert';
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// The device vault persists the encryption key. Each write uses a fresh nonce.
abstract interface class RecordStore {
  bool get importing;
  Future<String?> read({bool previous = false});
  Future<void> save(String raw);
}

class JournalStore implements RecordStore {
  static const legacy = 'xiaoman_bump_app_state_v1';
  static const _alias = 'xiaoman.local.v2';
  static const _vault = FlutterSecureStorage();
  final _cipher = AesGcm.with256bits();
  final DatabaseFactory factory;
  final String path;
  final SecretKey? testKey;
  Database? _db;
  SecretKey? _key;

  JournalStore(
      {DatabaseFactory? driver, this.path = 'xiaoman.db', this.testKey})
      : factory = driver ?? databaseFactory;

  Future<Database> _open() async {
    final db = _db ??= await factory.openDatabase(path,
        options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, _) async {
              await db.execute(
                  'CREATE TABLE journal (seq INTEGER PRIMARY KEY, body BLOB NOT NULL)');
            }));
    if (_key != null) return db;
    if (testKey != null) {
      _key = testKey;
      return db;
    }
    var encoded = await _vault.read(key: _alias);
    if (encoded == null) {
      if ((await db.query('journal', limit: 1)).isNotEmpty) {
        throw StateError('Unlock required');
      }
      final fresh =
          base64Encode(await (await _cipher.newSecretKey()).extractBytes());
      await _vault.write(key: _alias, value: fresh);
      encoded = await _vault.read(key: _alias);
      if (encoded != fresh) throw StateError('Vault unavailable');
    }
    _key = SecretKey(base64Decode(encoded!));
    return db;
  }

  Future<String> _unseal(Uint8List bytes) async {
    final box =
        SecretBox.fromConcatenation(bytes, nonceLength: 12, macLength: 16);
    return utf8.decode(await _cipher.decrypt(box, secretKey: _key!));
  }

  @override
  bool importing = false;
  @override
  Future<String?> read({bool previous = false}) async {
    final db = await _open();
    final rows = await db.query('journal',
        orderBy: 'seq DESC', limit: 1, offset: previous ? 1 : 0);
    if (rows.isNotEmpty) return _unseal(rows.single['body'] as Uint8List);
    if (previous) throw StateError('No previous snapshot');
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(legacy);
    importing = raw != null;
    return raw;
  }

  @override
  Future<void> save(String raw) async {
    final db = await _open();
    final body = (await _cipher.encrypt(utf8.encode(raw), secretKey: _key!))
        .concatenation();
    await db.transaction((tx) async {
      final id = await tx.insert('journal', {'body': body});
      if (importing) {
        final check =
            await tx.query('journal', where: 'seq = ?', whereArgs: [id]);
        if (await _unseal(check.single['body'] as Uint8List) != raw) {
          throw StateError('Migration failed');
        }
      }
      await tx.delete('journal', where: 'seq < ?', whereArgs: [id - 2]);
    });
    if (importing) {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.remove(legacy)) {
        throw StateError('Legacy cleanup failed');
      }
      importing = false;
    }
  }

  Future<void> close() async => _db?.close();
}
