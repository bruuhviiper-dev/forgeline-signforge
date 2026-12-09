import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/signed_document.dart';
import 'db_service.dart';

class DocumentService extends ChangeNotifier {
  final DbService _db;
  List<SignedDocument> _documents = [];
  bool _loading = false;

  DocumentService(this._db);

  List<SignedDocument> get documents => _documents;
  bool get loading => _loading;

  Future<void> init() async {
    _loading = true;
    notifyListeners();
    _documents = await _db.listDocuments();
    _loading = false;
    notifyListeners();
  }

  Future<SignedDocument?> importDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type:              FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
      allowMultiple:     false,
    );
    if (result == null || result.files.isEmpty) return null;

    final file = result.files.first;
    if (file.path == null) return null;

    final appDir  = await getApplicationDocumentsDirectory();
    final origDir = Directory('${appDir.path}/documents/originals');
    await origDir.create(recursive: true);

    final id  = const Uuid().v4();
    final ext = (file.extension ?? 'pdf').toLowerCase();
    final dest = '${origDir.path}/$id.$ext';
    await File(file.path!).copy(dest);

    final doc = SignedDocument(
      id:           id,
      name:         file.name,
      originalPath: dest,
      type:         ext == 'pdf' ? 'pdf' : 'image',
      createdAt:    DateTime.now(),
    );

    await _db.insertDocument(doc);
    _documents = [doc, ..._documents];
    notifyListeners();
    return doc;
  }

  Future<void> markSigned(String id, String signedPath, {String? signatureId}) async {
    final idx = _documents.indexWhere((d) => d.id == id);
    if (idx < 0) return;
    final updated = _documents[idx].copyWith(
      signedPath:  signedPath,
      signatureId: signatureId,
    );
    await _db.updateDocument(updated);
    _documents[idx] = updated;
    notifyListeners();
  }

  Future<void> deleteDocument(SignedDocument doc) async {
    final orig = File(doc.originalPath);
    if (await orig.exists()) await orig.delete();
    if (doc.signedPath != null) {
      final signed = File(doc.signedPath!);
      if (await signed.exists()) await signed.delete();
    }
    await _db.deleteDocument(doc.id);
    _documents.removeWhere((d) => d.id == doc.id);
    notifyListeners();
  }
}
