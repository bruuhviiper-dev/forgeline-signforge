import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/signed_document.dart';
import '../models/signature_profile.dart';

class DbService {
  static Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'signforge.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE documents (
            id           TEXT PRIMARY KEY,
            name         TEXT NOT NULL,
            original_path TEXT NOT NULL,
            signed_path  TEXT,
            type         TEXT NOT NULL,
            created_at   INTEGER NOT NULL,
            signature_id TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE signature_profiles (
            id          TEXT PRIMARY KEY,
            name        TEXT NOT NULL,
            image_path  TEXT NOT NULL,
            created_at  INTEGER NOT NULL,
            is_default  INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  // Documents
  Future<void> insertDocument(SignedDocument doc) async {
    final d = await db;
    await d.insert('documents', doc.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<SignedDocument>> listDocuments() async {
    final d = await db;
    final rows = await d.query('documents', orderBy: 'created_at DESC');
    return rows.map(SignedDocument.fromMap).toList();
  }

  Future<void> updateDocument(SignedDocument doc) async {
    final d = await db;
    await d.update('documents', doc.toMap(),
        where: 'id = ?', whereArgs: [doc.id]);
  }

  Future<void> deleteDocument(String id) async {
    final d = await db;
    await d.delete('documents', where: 'id = ?', whereArgs: [id]);
  }

  // Signature profiles
  Future<void> insertProfile(SignatureProfile p) async {
    final d = await db;
    await d.insert('signature_profiles', p.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<SignatureProfile>> listProfiles() async {
    final d = await db;
    final rows = await d.query('signature_profiles', orderBy: 'created_at DESC');
    return rows.map(SignatureProfile.fromMap).toList();
  }

  Future<void> updateProfile(SignatureProfile p) async {
    final d = await db;
    await d.update('signature_profiles', p.toMap(),
        where: 'id = ?', whereArgs: [p.id]);
  }

  Future<void> deleteProfile(String id) async {
    final d = await db;
    await d.delete('signature_profiles', where: 'id = ?', whereArgs: [id]);
  }
}
