import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  bool get _isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<String> uploadParcelPhoto(String bookingId, File file) async {
    if (!_isFirebaseAvailable) {
      await Future.delayed(const Duration(milliseconds: 500));
      // Return local file path as the mock URL (Image.file will render it successfully)
      return file.path;
    }
    try {
      final ref = _storage.ref().child('parcels').child(bookingId).child('photo.jpg');
      final uploadTask = await ref.putFile(file);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception("Storage upload failed: $e");
    }
  }
}
