import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_date.dart';
import '../../core/network/network_providers.dart';
import '../models/memory.dart';

/// `/memories` endpoints. Photos are referenced by upload key.
class MemoryRepository {
  MemoryRepository(this._api);

  final ApiClient _api;

  Memory _memory(dynamic json) =>
      Memory.fromJson(json as Map<String, dynamic>);

  /// Every memory of the couple, newest first, following the cursor
  /// through all pages.
  Future<List<Memory>> fetchAll() async {
    final all = <Memory>[];
    String? cursor;
    do {
      final page = await _api.get('/memories', query: {
        'limit': 100,
        'cursor': ?cursor,
      }) as Map<String, dynamic>;
      all.addAll((page['items'] as List<dynamic>).map(_memory));
      cursor = page['nextCursor'] as String?;
    } while (cursor != null);
    return all;
  }

  Future<Memory> create({
    required String title,
    required DateTime date,
    required List<String> photoKeys,
    String note = '',
  }) async =>
      _memory(await _api.post('/memories', body: {
        'title': title,
        'date': apiDate(date),
        'note': note,
        'photoKeys': photoKeys,
        if (photoKeys.isNotEmpty) 'coverKey': photoKeys.first,
      }));

  /// [photoKeys] replaces the whole gallery; its first key becomes the
  /// cover.
  Future<Memory> update(
    String id, {
    String? title,
    DateTime? date,
    String? note,
    List<String>? photoKeys,
  }) async =>
      _memory(await _api.patch('/memories/$id', body: {
        'title': ?title,
        if (date != null) 'date': apiDate(date),
        'note': ?note,
        if (photoKeys != null) ...{
          'photoKeys': photoKeys,
          'coverKey': photoKeys.isEmpty ? null : photoKeys.first,
        },
      }));

  Future<void> delete(String id) => _api.delete('/memories/$id');
}

final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  return MemoryRepository(ref.watch(apiClientProvider));
});
