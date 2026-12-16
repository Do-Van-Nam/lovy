import 'package:flutter/foundation.dart';

import '../../core/network/api_date.dart';
import 'partner.dart';

/// The pair plus the anniversary the home counter is built from.
@immutable
class Couple {
  const Couple({
    this.id = '',
    required this.you,
    required this.partner,
    required this.since,
    this.counterLabel = '',
    this.anniversaryReminder = true,
    this.inviteCode,
    this.paired = false,
  });

  final String id;

  /// The caller's own profile; [partner] is the other one.
  final Partner you;
  final Partner partner;

  /// The day the relationship started — the home counter's origin.
  final DateTime since;

  /// Caption above the day count; empty falls back to the localized default.
  final String counterLabel;
  final bool anniversaryReminder;

  /// Code the partner types to link their account; null once [paired].
  final String? inviteCode;

  /// True when both profiles are linked to an account.
  final bool paired;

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
      id: id,
      you: you ?? this.you,
      partner: partner ?? this.partner,
      since: since ?? this.since,
      counterLabel: counterLabel ?? this.counterLabel,
      anniversaryReminder: anniversaryReminder ?? this.anniversaryReminder,
      inviteCode: inviteCode,
      paired: paired,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'you': you.toJson(),
        'partner': partner.toJson(),
        'since': apiDate(since),
        'counterLabel': counterLabel,
        'anniversaryReminder': anniversaryReminder,
        'inviteCode': inviteCode,
        'paired': paired,
      };

  factory Couple.fromJson(Map<String, dynamic> json) => Couple(
        id: json['id'] as String? ?? '',
        you: Partner.fromJson(json['you'] as Map<String, dynamic>),
        partner: Partner.fromJson(json['partner'] as Map<String, dynamic>),
        since: parseApiDate(json['since'] as String),
        counterLabel: json['counterLabel'] as String? ?? '',
        anniversaryReminder: json['anniversaryReminder'] as bool? ?? true,
        inviteCode: json['inviteCode'] as String?,
        paired: json['paired'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      other is Couple &&
      other.id == id &&
      other.you == you &&
      other.partner == partner &&
      other.since == since &&
      other.counterLabel == counterLabel &&
      other.anniversaryReminder == anniversaryReminder &&
      other.inviteCode == inviteCode &&
      other.paired == paired;

  @override
  int get hashCode =>
      Object.hash(id, you, partner, since, counterLabel, anniversaryReminder,
          inviteCode, paired);
}
