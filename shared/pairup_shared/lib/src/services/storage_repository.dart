import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

/// Why a photo could not be uploaded.
enum PhotoUploadFailureReason { compressionFailed, tooLarge, uploadFailed }

class PhotoUploadFailure implements Exception {
  const PhotoUploadFailure(this.reason);

  final PhotoUploadFailureReason reason;

  @override
  String toString() => 'PhotoUploadFailure(${reason.name})';
}

/// Turns the image file at a path into JPEG bytes ready for upload.
typedef ImageCompressor = Future<Uint8List?> Function(String filePath);

/// Uploads profile photos to `users/{uid}/photos/` in Firebase Storage.
class StorageRepository {
  StorageRepository(this._storage, {ImageCompressor? compressor})
    : _compress = compressor ?? _defaultCompressor;

  final FirebaseStorage _storage;
  final ImageCompressor _compress;

  /// Longest side of an uploaded photo, in pixels.
  static const maxDimension = 1080;
  static const jpegQuality = 80;

  /// Storage rules reject anything larger.
  static const maxBytes = 5 * 1024 * 1024;

  static Future<Uint8List?> _defaultCompressor(String filePath) {
    return FlutterImageCompress.compressWithFile(
      filePath,
      minWidth: maxDimension,
      minHeight: maxDimension,
      quality: jpegQuality,
      format: CompressFormat.jpeg,
    );
  }

  /// Compresses the image at [filePath], uploads it and returns its download URL.
  Future<String> uploadProfilePhoto({required String uid, required String filePath}) async {
    final bytes = await _compress(filePath);
    if (bytes == null || bytes.isEmpty) {
      throw const PhotoUploadFailure(PhotoUploadFailureReason.compressionFailed);
    }
    if (bytes.length > maxBytes) {
      throw const PhotoUploadFailure(PhotoUploadFailureReason.tooLarge);
    }

    final ref = _storage.ref('users/$uid/photos/${DateTime.now().microsecondsSinceEpoch}.jpg');
    try {
      await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      return await ref.getDownloadURL();
    } on FirebaseException {
      throw const PhotoUploadFailure(PhotoUploadFailureReason.uploadFailed);
    }
  }

  /// Deletes the photo behind [downloadUrl]; a photo that is already gone is fine.
  Future<void> deletePhoto(String downloadUrl) async {
    try {
      await _storage.refFromURL(downloadUrl).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }
}
