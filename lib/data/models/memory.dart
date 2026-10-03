import 'package:flutter/foundation.dart';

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
  });

  final String id;
  final String title;
  final DateTime date;

  /// Asset or file path of the cover image.
  final String cover;
  final String note;

  /// Asset or file paths of every photo in this memory.
  final List<String> photos;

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
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'cover': cover,
        'note': note,
        'photos': photos,
      };

  factory Memory.fromJson(Map<String, dynamic> json) => Memory(
        id: json['id'] as String,
        title: json['title'] as String,
        date: DateTime.parse(json['date'] as String),
        cover: json['cover'] as String,
        note: json['note'] as String? ?? '',
        photos: (json['photos'] as List<dynamic>? ?? const [])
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
