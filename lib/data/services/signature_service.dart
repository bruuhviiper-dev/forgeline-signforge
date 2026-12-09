import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/signature_profile.dart';
import 'db_service.dart';

class SignatureService {
  final DbService _db;
  SignatureService(this._db);

  Future<List<SignatureProfile>> listProfiles() => _db.listProfiles();

  Future<SignatureProfile> saveProfile({
    required String    name,
    required Uint8List pngBytes,
  }) async {
    final appDir   = await getApplicationDocumentsDirectory();
    final sigDir   = Directory('${appDir.path}/signatures');
    await sigDir.create(recursive: true);

    final id      = const Uuid().v4();
    final imgPath = '${sigDir.path}/$id.png';
    await File(imgPath).writeAsBytes(pngBytes);

    final profile = SignatureProfile(
      id:        id,
      name:      name,
      imagePath: imgPath,
      createdAt: DateTime.now(),
    );
    await _db.insertProfile(profile);
    return profile;
  }

  Future<void> deleteProfile(SignatureProfile profile) async {
    final f = File(profile.imagePath);
    if (await f.exists()) await f.delete();
    await _db.deleteProfile(profile.id);
  }
}
