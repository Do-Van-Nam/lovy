import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/partner.dart';
import '../../memories/providers/memories_provider.dart';
import '../../shell/providers/couple_provider.dart';

/// One partner as filled in on the onboarding form; nothing is required
/// until the user tries to finish.
@immutable
class PartnerDraft {
  const PartnerDraft({
    this.name = '',
    this.nickname = '',
    this.birthday,
    this.avatar,
  });

  final String name;
  final String nickname;
  final DateTime? birthday;
  final String? avatar;

  bool get isComplete => name.trim().isNotEmpty && birthday != null;

  PartnerDraft copyWith({
    String? name,
    String? nickname,
    DateTime? birthday,
    String? avatar,
  }) {
    return PartnerDraft(
      name: name ?? this.name,
      nickname: nickname ?? this.nickname,
      birthday: birthday ?? this.birthday,
      avatar: avatar ?? this.avatar,
    );
  }

  Partner toPartner(String id) => Partner(
    id: id,
    name: name.trim(),
    nickname: nickname.trim(),
    birthday: birthday!,
    avatar: avatar,
  );
}

/// Everything the onboarding steps collect before it becomes a [Couple].
@immutable
class OnboardDraft {
  const OnboardDraft({
    this.since,
    this.him = const PartnerDraft(),
    this.her = const PartnerDraft(),
    this.meIsHim = true,
  });

  /// The day the relationship started.
  final DateTime? since;
  final PartnerDraft him;
  final PartnerDraft her;

  /// Which of the two profiles belongs to the person signing up; the
  /// other one waits for the partner to claim it with the invite code.
  final bool meIsHim;

  bool get isComplete => since != null && him.isComplete && her.isComplete;

  OnboardDraft copyWith({
    DateTime? since,
    PartnerDraft? him,
    PartnerDraft? her,
    bool? meIsHim,
  }) {
    return OnboardDraft(
      since: since ?? this.since,
      him: him ?? this.him,
      her: her ?? this.her,
      meIsHim: meIsHim ?? this.meIsHim,
    );
  }
}

class OnboardNotifier extends StateNotifier<OnboardDraft> {
  OnboardNotifier(this._ref) : super(const OnboardDraft());

  final Ref _ref;

  void setSince(DateTime since) => state = state.copyWith(since: since);

  void updateHim(PartnerDraft Function(PartnerDraft) update) =>
      state = state.copyWith(him: update(state.him));

  void updateHer(PartnerDraft Function(PartnerDraft) update) =>
      state = state.copyWith(her: update(state.her));

  void setMeIsHim(bool value) => state = state.copyWith(meIsHim: value);

  /// Creates the couple on the server (uploading picked avatars) with the
  /// profile marked as "me" as `you`. The couple starts with no memories.
  Future<void> finish() async {
    final draft = state;
    assert(draft.isComplete, 'finish() called on an incomplete draft');
    final him = draft.him.toPartner('');
    final her = draft.her.toPartner('');
    await _ref.read(coupleProvider.notifier).create(
          since: draft.since!,
          you: draft.meIsHim ? him : her,
          partner: draft.meIsHim ? her : him,
        );
    _ref.read(memoriesProvider.notifier).clear();
  }
}

final onboardProvider =
    StateNotifierProvider.autoDispose<OnboardNotifier, OnboardDraft>((ref) {
      return OnboardNotifier(ref);
    });
