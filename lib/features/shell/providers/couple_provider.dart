import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/couple.dart';
import '../../../data/models/partner.dart';
import '../../../data/repositories/couple_repository.dart';
import '../../../data/repositories/upload_repository.dart';
import '../../../shared/widgets/lovy_image.dart';
import '../../auth/providers/session_provider.dart';
import '../../memories/providers/memories_provider.dart';

/// The couple profile behind the home header, partner card, the
/// "ngày bên nhau" counter and the invite code in settings.
///
/// Holds [placeholder] until [load] (run by the splash) brings in the
/// server copy; every edit goes to the API and adopts its answer.
class CoupleNotifier extends StateNotifier<Couple> {
  CoupleNotifier(this._ref) : super(placeholder);

  final Ref _ref;

  /// Stand-in before the first load; never shown once the splash is done.
  static final Couple placeholder = Couple(
    you: Partner(id: '', name: '', nickname: '', birthday: DateTime(2000)),
    partner: Partner(id: '', name: '', nickname: '', birthday: DateTime(2000)),
    since: DateTime(2024),
  );

  CoupleRepository get _repo => _ref.read(coupleRepositoryProvider);
  UploadRepository get _uploads => _ref.read(uploadRepositoryProvider);
  SessionNotifier get _session => _ref.read(sessionProvider.notifier);

  bool get loaded => state.id.isNotEmpty;

  Couple _adopt(Couple couple) {
    if (mounted) state = couple;
    _session.setCoupleId(couple.id);
    return couple;
  }

  /// Fetches the couple; null when the user has none (go to onboarding).
  Future<Couple?> load() async {
    final couple = await _repo.fetch();
    if (couple == null) {
      if (mounted) state = placeholder;
      _session.setCoupleId(null);
      return null;
    }
    return _adopt(couple);
  }

  Future<String?> _uploadAvatar(String? avatar) async {
    if (avatar == null || !LovyImage.isLocalFile(avatar)) return null;
    return _uploads.upload(avatar, UploadPurpose.avatar);
  }

  /// Onboarding: creates the couple with the caller as [you].
  Future<Couple> create({
    required DateTime since,
    required Partner you,
    required Partner partner,
  }) async {
    final keys = await Future.wait([
      _uploadAvatar(you.avatar),
      _uploadAvatar(partner.avatar),
    ]);
    PartnerInput input(Partner p, String? key) => PartnerInput(
          name: p.name,
          nickname: p.nickname,
          birthday: p.birthday,
          avatarKey: key,
        );
    return _adopt(await _repo.create(
      since: since,
      you: input(you, keys[0]),
      partner: input(partner, keys[1]),
    ));
  }

  /// Profile sheet. A newly picked (local) avatar is uploaded first.
  Future<void> updatePartner(Partner partner) async {
    final key = await _uploadAvatar(partner.avatar);
    _adopt(await _repo.updatePartner(
      partner.id,
      name: partner.name,
      nickname: partner.nickname,
      birthday: partner.birthday,
      avatarKey: key,
    ));
  }

  /// Counter sheet: start date, caption and yearly reminder in one call.
  Future<void> updateCounter({
    DateTime? since,
    String? counterLabel,
    bool? anniversaryReminder,
  }) async {
    _adopt(await _repo.update(
      since: since,
      counterLabel: counterLabel,
      anniversaryReminder: anniversaryReminder,
    ));
  }

  Future<void> regenerateInviteCode() async =>
      _adopt(await _repo.regenerateInviteCode());

  /// Links to the partner's couple. With [replaceCurrent], a couple the
  /// user set up alone (and its memories) is dropped for that one.
  Future<Couple> join(String code, {bool replaceCurrent = false}) async {
    final couple =
        _adopt(await _repo.join(code, replaceCurrent: replaceCurrent));
    await _ref.read(memoriesProvider.notifier).load();
    return couple;
  }

  /// Unlinks from the partner (or deletes a couple the user is alone in).
  /// Afterwards the user has no couple and goes back to onboarding.
  Future<void> leave() async {
    await _repo.leave();
    if (mounted) state = placeholder;
    _ref.read(memoriesProvider.notifier).clear();
    _session.setCoupleId(null);
  }
}

final coupleProvider =
    StateNotifierProvider<CoupleNotifier, Couple>((ref) {
  // Rebuilt per account: signing out never leaves the last couple behind.
  ref.watch(sessionUserIdProvider);
  return CoupleNotifier(ref);
});
