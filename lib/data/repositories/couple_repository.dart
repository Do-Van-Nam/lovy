import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_date.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/network_providers.dart';
import '../models/couple.dart';

/// One partner as sent to `POST /couple`.
class PartnerInput {
  const PartnerInput({
    required this.name,
    required this.birthday,
    this.nickname = '',
    this.avatarKey,
  });

  final String name;
  final String nickname;
  final DateTime birthday;
  final String? avatarKey;

  Map<String, dynamic> toJson() => {
        'name': name,
        'nickname': nickname,
        'birthday': apiDate(birthday),
        'avatarKey': ?avatarKey,
      };
}

/// `/couple` endpoints. Every call returns the couple as the caller sees
/// it: `you` is always their own profile.
class CoupleRepository {
  CoupleRepository(this._api);

  final ApiClient _api;

  Couple _couple(dynamic json) =>
      Couple.fromJson(json as Map<String, dynamic>);

  /// The caller's couple, or null when they have none yet.
  Future<Couple?> fetch() async {
    try {
      return _couple(await _api.get('/couple'));
    } on ApiException catch (e) {
      if (e.code == ApiErrorCode.coupleNotFound) return null;
      rethrow;
    }
  }

  Future<Couple> create({
    required DateTime since,
    required PartnerInput you,
    required PartnerInput partner,
  }) async =>
      _couple(await _api.post('/couple', body: {
        'since': apiDate(since),
        'you': you.toJson(),
        'partner': partner.toJson(),
      }));

  Future<Couple> update({
    DateTime? since,
    String? counterLabel,
    bool? anniversaryReminder,
  }) async =>
      _couple(await _api.patch('/couple', body: {
        if (since != null) 'since': apiDate(since),
        'counterLabel': ?counterLabel,
        'anniversaryReminder': ?anniversaryReminder,
      }));

  /// [avatarKey] null leaves the avatar as is unless [removeAvatar].
  Future<Couple> updatePartner(
    String partnerId, {
    String? name,
    String? nickname,
    DateTime? birthday,
    String? avatarKey,
    bool removeAvatar = false,
  }) async =>
      _couple(await _api.patch('/couple/partners/$partnerId', body: {
        'name': ?name,
        'nickname': ?nickname,
        if (birthday != null) 'birthday': apiDate(birthday),
        if (avatarKey != null || removeAvatar) 'avatarKey': avatarKey,
      }));

  /// Issues a fresh invite code; the old one stops working.
  Future<Couple> regenerateInviteCode() async =>
      _couple(await _api.post('/couple/invite-code'));

  /// Claims the open profile of the couple behind [code].
  ///
  /// [replaceCurrent] lets a user who set up a couple alone drop it (and
  /// its memories) for the partner's one.
  Future<Couple> join(String code, {bool replaceCurrent = false}) async =>
      _couple(await _api.post('/couple/join', body: {
        'inviteCode': code.trim().toUpperCase(),
        'replaceCurrent': replaceCurrent,
      }));

  Future<void> leave() => _api.post('/couple/leave');
}

final coupleRepositoryProvider = Provider<CoupleRepository>((ref) {
  return CoupleRepository(ref.watch(apiClientProvider));
});
