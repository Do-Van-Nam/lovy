import 'package:flutter/foundation.dart';

import 'partner.dart';

/// The pair plus the anniversary the home counter is built from.
@immutable
class Couple {
  const Couple({
    required this.you,
    required this.partner,
    required this.since,
    this.counterLabel = '',
    this.anniversaryReminder = true,
  });

  final Partner you;
  final Partner partner;

  /// The day the relationship started — the home counter's origin.
  final DateTime since;

  /// Caption above the day count; empty falls back to the localized default.
  final String counterLabel;
  final bool anniversaryReminder;

  /// Days elapsed since [since], counted in whole local days.
  int daysTogether(DateTime now) {
    final a = DateTime(since.year, since.month, since.day);
    final b = DateTime(now.year, now.month, now.day);
    return b.difference(a).inDays;
  }

  /// The next whole-year anniversary at or after [now].
  DateTime nextAnniversary(DateTime now) {
    final years = now.year - since.year;
    var next = DateTime(since.year + years, since.month, since.day);
    if (next.isBefore(DateTime(now.year, now.month, now.day))) {
      next = DateTime(since.year + years + 1, since.month, since.day);
    }
    return next;
  }

  /// Which anniversary [nextAnniversary] is — 3 for the 3-year mark.
  int nextAnniversaryYears(DateTime now) =>
      nextAnniversary(now).year - since.year;

  /// Days remaining until [nextAnniversary].
  int daysToAnniversary(DateTime now) => nextAnniversary(now)
      .difference(DateTime(now.year, now.month, now.day))
      .inDays;

  Couple copyWith({
    Partner? you,
    Partner? partner,
    DateTime? since,
    String? counterLabel,
    bool? anniversaryReminder,
  }) {
    return Couple(
      you: you ?? this.you,
      partner: partner ?? this.partner,
      since: since ?? this.since,
      counterLabel: counterLabel ?? this.counterLabel,
      anniversaryReminder: anniversaryReminder ?? this.anniversaryReminder,
    );
  }

  Map<String, dynamic> toJson() => {
        'you': you.toJson(),
        'partner': partner.toJson(),
        'since': since.toIso8601String(),
        'counterLabel': counterLabel,
        'anniversaryReminder': anniversaryReminder,
      };

  factory Couple.fromJson(Map<String, dynamic> json) => Couple(
        you: Partner.fromJson(json['you'] as Map<String, dynamic>),
        partner: Partner.fromJson(json['partner'] as Map<String, dynamic>),
        since: DateTime.parse(json['since'] as String),
        counterLabel: json['counterLabel'] as String? ?? '',
        anniversaryReminder: json['anniversaryReminder'] as bool? ?? true,
      );

  @override
  bool operator ==(Object other) =>
      other is Couple &&
      other.you == you &&
      other.partner == partner &&
      other.since == since &&
      other.counterLabel == counterLabel &&
      other.anniversaryReminder == anniversaryReminder;

  @override
  int get hashCode =>
      Object.hash(you, partner, since, counterLabel, anniversaryReminder);
}
