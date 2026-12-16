import 'package:flutter/foundation.dart';

import '../../core/network/api_date.dart';

/// A saved moment: a cover photo, a date, a note and its gallery.
@immutable
class Memory {
  const Memory({
    required this.id,
    required this.title,
    required this.date,
    required this.cover,
    this.note = '',
    this.photos = const <String>[],
    this.photoKeys = const <String>[],
  });

  final String id;
  final String title;
  final DateTime date;

  /// URL of the cover photo (empty when the memory has none).
  final String cover;
  final String note;

  /// URLs of every photo, in gallery order. While editing, entries may also
  /// be local file paths that have not been uploaded yet.
  final List<String> photos;

  /// Storage keys matching [photos] one to one (uploaded photos only).
  final List<String> photoKeys;

  /// Storage key of [photo] if it is an uploaded photo of this memory.
  String? keyOf(String photo) {
    final i = photos.indexOf(photo);
    return i >= 0 && i < photoKeys.length ? photoKeys[i] : null;
  }

  int get photoCount => photos.isEmpty ? 1 : photos.length;

  Memory copyWith({
    String? title,
    DateTime? date,
    String? cover,
    String? note,
    List<String>? photos,
  }) {
    return Memory(
      id: id,
      title: title ?? this.title,
      date: date ?? this.date,
      cover: cover ?? this.cover,
      note: note ?? this.note,
      photos: photos ?? this.photos,
      photoKeys: photoKeys,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': apiDate(date),
        'cover': cover,
        'note': note,
        'photos': photos,
        'photoKeys': photoKeys,
      };

  factory Memory.fromJson(Map<String, dynamic> json) => Memory(
        id: json['id'] as String,
        title: json['title'] as String,
        date: parseApiDate(json['date'] as String),
        cover: json['cover'] as String,
        note: json['note'] as String? ?? '',
        photos: (json['photos'] as List<dynamic>? ?? const [])
            .cast<String>(),
        photoKeys: (json['photoKeys'] as List<dynamic>? ?? const [])
            .cast<String>(),
      );

  @override
  bool operator ==(Object other) =>
      other is Memory &&
      other.id == id &&
      other.title == title &&
      other.date == date &&
      other.cover == cover &&
      other.note == note &&
      listEquals(other.photos, photos);

  @override
  int get hashCode =>
      Object.hash(id, title, date, cover, note, Object.hashAll(photos));
}
