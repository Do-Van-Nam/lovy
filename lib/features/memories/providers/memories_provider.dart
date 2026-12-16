import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/memory.dart';
import '../../../data/repositories/memory_repository.dart';
import '../../../data/repositories/upload_repository.dart';
import '../../../shared/widgets/lovy_image.dart';
import '../../auth/providers/session_provider.dart';

/// Which view the memories screen is showing.
enum MemoriesTab { grid, calendar }

/// All of the couple's memories, newest first, mirrored from the API.
///
/// Local photo paths (camera, gallery) are uploaded before a memory is
/// saved; the list then adopts the server's copy with readable URLs.
class MemoriesNotifier extends StateNotifier<List<Memory>> {
  MemoriesNotifier(this._ref) : super(const []);

  final Ref _ref;

  MemoryRepository get _repo => _ref.read(memoryRepositoryProvider);
  UploadRepository get _uploads => _ref.read(uploadRepositoryProvider);

  static List<Memory> _sorted(List<Memory> list) {
    final copy = [...list]..sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(copy);
  }

  void _set(List<Memory> next) {
    if (mounted) state = _sorted(next);
  }

  Future<void> load() async => _set(await _repo.fetchAll());

  /// Keys for [photos] in order: already-uploaded photos of [original]
  /// keep their key, local files are uploaded.
  Future<List<String>> _keysFor(List<String> photos, Memory? original) async {
    final keys = List<String?>.filled(photos.length, null);
    final pending = <int>[];
    for (var i = 0; i < photos.length; i++) {
      final known = original?.keyOf(photos[i]);
      if (known != null) {
        keys[i] = known;
      } else if (LovyImage.isLocalFile(photos[i])) {
        pending.add(i);
      }
    }
    final uploaded = await _uploads.uploadAll(
      [for (final i in pending) photos[i]],
      UploadPurpose.memoryPhoto,
    );
    for (var j = 0; j < pending.length; j++) {
      keys[pending[j]] = uploaded[j];
    }
    return keys.whereType<String>().toList();
  }

  /// Uploads [photos] and creates the memory; returns its new id.
  Future<String> add({
    required String title,
    required DateTime date,
    required List<String> photos,
    String note = '',
  }) async {
    final memory = await _repo.create(
      title: title,
      date: date,
      note: note,
      photoKeys: await _keysFor(photos, null),
    );
    _set([...state, memory]);
    return memory.id;
  }

  /// Saves an edited copy of a memory. Its [Memory.photos] may mix photos
  /// already in the memory with new local files, in the new order.
  Future<void> update(Memory memory) async {
    final original = byId(memory.id);
    final saved = await _repo.update(
      memory.id,
      title: memory.title,
      date: memory.date,
      note: memory.note,
      photoKeys: await _keysFor(memory.photos, original),
    );
    _set([
      for (final m in state)
        if (m.id == saved.id) saved else m,
    ]);
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    _set([
      for (final m in state)
        if (m.id != id) m,
    ]);
  }

  /// Forgets the local copy (after leaving the couple).
  void clear() => _set(const []);

  Memory? byId(String id) {
    for (final m in state) {
      if (m.id == id) return m;
    }
    return null;
  }
}

final memoriesProvider =
    StateNotifierProvider<MemoriesNotifier, List<Memory>>((ref) {
  ref.watch(sessionUserIdProvider);
  return MemoriesNotifier(ref);
});

/// Looks one memory up by id, so detail screens rebuild on edits.
final memoryByIdProvider = Provider.family<Memory?, String>((ref, id) {
  final memories = ref.watch(memoriesProvider);
  for (final m in memories) {
    if (m.id == id) return m;
  }
  return null;
});

/// Every photo across every memory, newest memory first — the source of
/// the memories grid.
final allPhotosProvider = Provider<List<({String memoryId, String src})>>(
  (ref) {
    final memories = ref.watch(memoriesProvider);
    return [
      for (final m in memories)
        for (final p in m.photos) (memoryId: m.id, src: p),
    ];
  },
);

/// Grid / calendar tab selection on the memories screen.
final memoriesTabProvider =
    StateProvider<MemoriesTab>((ref) => MemoriesTab.grid);

/// Total photo count shown in the memories header and stat bar.
final photoCountProvider = Provider<int>(
  (ref) => ref.watch(allPhotosProvider).length,
);

/// How many distinct months the memories span — the second stat.
final memoryMonthCountProvider = Provider<int>((ref) {
  final memories = ref.watch(memoriesProvider);
  return memories.map((m) => m.date.year * 12 + m.date.month).toSet().length;
});

/// Every month that holds at least one memory, newest month first, each
/// with that month's memories — the source of the calendar tab.
///
/// The current month is always included even when empty, so the calendar
/// opens on a familiar month and its "+" cell stays reachable.
final memoryMonthsProvider =
    Provider<List<({DateTime month, List<Memory> memories})>>((ref) {
  final memories = ref.watch(memoriesProvider);

  final byMonth = <DateTime, List<Memory>>{};
  final now = DateTime.now();
  byMonth[DateTime(now.year, now.month)] = [];

  for (final m in memories) {
    byMonth.putIfAbsent(DateTime(m.date.year, m.date.month), () => []).add(m);
  }

  final months = byMonth.keys.toList()..sort((a, b) => b.compareTo(a));
  return [
    for (final month in months) (month: month, memories: byMonth[month]!),
  ];
});
