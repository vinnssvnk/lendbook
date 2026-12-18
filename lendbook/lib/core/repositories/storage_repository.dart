import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class StorageFailure implements Exception {
  final String message;
  const StorageFailure(this.message);

  @override
  String toString() => message;
}


abstract interface class StorageRepository {
  Future<String> uploadImage({
    required Uint8List bytes,
    required String folder,
    required String fileExtension,
  });
}


class FirebaseStorageRepository implements StorageRepository {
  FirebaseStorageRepository({FirebaseStorage? storage, FirebaseAuth? auth})
      : _storage = storage ?? FirebaseStorage.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseStorage _storage;
  final FirebaseAuth _auth;

  @override
  Future<String> uploadImage({
    required Uint8List bytes,
    required String folder,
    required String fileExtension,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const StorageFailure('Увійдіть в акаунт, щоб завантажити фото');
    }

    final ext = fileExtension.toLowerCase();
    final ref = _storage.ref().child(
          'users/$uid/$folder/${DateTime.now().millisecondsSinceEpoch}.$ext',
        );

    try {
      await ref.putData(bytes, SettableMetadata(contentType: _contentType(ext)));
      return await ref.getDownloadURL();
    } on FirebaseException catch (e) {
      throw StorageFailure('Не вдалося завантажити фото: ${e.message}');
    } catch (_) {
      throw const StorageFailure('Не вдалося завантажити фото');
    }
  }

  String _contentType(String ext) => switch (ext) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        'gif' => 'image/gif',
        _ => 'image/jpeg',
      };
}