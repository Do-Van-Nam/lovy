import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/network_providers.dart';

/// What an uploaded photo is for; decides where the API files it.
enum UploadPurpose {
  memoryPhoto('memory-photo'),
  avatar('avatar');

  const UploadPurpose(this.wire);
  final String wire;
}

/// Sends local photos to storage: asks the API for a presigned URL, then
/// PUTs the bytes there directly. The returned key is what memory and
/// partner requests reference.
class UploadRepository {
  UploadRepository(this._api);

  final ApiClient _api;

  /// Mirrors `UPLOAD_MAX_BYTES` on the server.
  static const maxBytes = 15 * 1024 * 1024;

  static String _contentType(String path) {
    final dot = path.lastIndexOf('.');
    final ext = dot < 0 ? '' : path.substring(dot + 1).toLowerCase();
    return switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      'heif' => 'image/heif',
      _ => 'image/jpeg',
    };
  }

  /// Uploads the file at [path] and returns its storage key.
  Future<String> upload(String path, UploadPurpose purpose) async {
    final bytes = await File(path).readAsBytes();
    if (bytes.length > maxBytes) {
      throw const ApiException(
        code: ApiErrorCode.payloadTooLarge,
        status: 413,
      );
    }
    final presign = await _api.post(
      '/uploads/presign',
      body: {
        'purpose': purpose.wire,
        'contentType': _contentType(path),
        'size': bytes.length,
      },
    ) as Map<String, dynamic>;

    await _api.putBytes(
      presign['uploadUrl'] as String,
      bytes,
      headers: (presign['headers'] as Map<String, dynamic>? ?? const {})
          .map((k, v) => MapEntry(k, v.toString())),
    );
    return presign['key'] as String;
  }

  /// Uploads several files, a few at a time, keeping their order.
  Future<List<String>> uploadAll(
    List<String> paths,
    UploadPurpose purpose,
  ) async {
    const parallel = 3;
    final keys = List<String?>.filled(paths.length, null);
    for (var start = 0; start < paths.length; start += parallel) {
      final end = (start + parallel).clamp(0, paths.length);
      await Future.wait([
        for (var i = start; i < end; i++)
          upload(paths[i], purpose).then((k) => keys[i] = k),
      ]);
    }
    return keys.cast<String>();
  }
}

final uploadRepositoryProvider = Provider<UploadRepository>((ref) {
  return UploadRepository(ref.watch(apiClientProvider));
});
