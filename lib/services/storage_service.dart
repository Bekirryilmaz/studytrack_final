import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> uploadProfilePicture(String userId, File imageFile) async {
    try {
      String filePath = 'profile_pictures/$userId.jpg';
      Reference ref = _storage.ref().child(filePath);

      // Dosyayı yükle
      UploadTask uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      print('Profil fotoğrafı yükleme hatası: $e');
      return null;
    }
  }

  Future<String?> uploadPostImage(String postId, File imageFile) async {
    try {
      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String filePath = 'post_images/${postId}_$timestamp.jpg';
      Reference ref = _storage.ref().child(filePath);

      UploadTask uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      print('Post görseli yükleme hatası: $e');
      return null;
    }
  }

  Future<bool> deleteProfilePicture(String userId) async {
    try {
      String filePath = 'profile_pictures/$userId.jpg';
      await _storage.ref().child(filePath).delete();
      return true;
    } catch (e) {
      print('Silme hatası: $e');
      return false;
    }
  }
}
