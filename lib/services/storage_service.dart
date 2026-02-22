import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  Future<String> uploadPhoto(File file, String caseId) async {
    final fileName = '${_uuid.v4()}.jpg';
    final ref = _storage.ref().child('cases/$caseId/$fileName');
    final task = await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return await task.ref.getDownloadURL();
  }

  Future<List<String>> uploadPhotos(List<File> files, String caseId) =>
      Future.wait(files.map((f) => uploadPhoto(f, caseId)));
}
