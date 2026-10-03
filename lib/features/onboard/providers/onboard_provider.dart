import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/couple.dart';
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
  });

  /// The day the relationship started.
  final DateTime? since;
  final PartnerDraft him;
  final PartnerDraft her;

  bool get isComplete => since != null && him.isComplete && her.isComplete;

  OnboardDraft copyWith({
    DateTime? since,
    PartnerDraft? him,
    PartnerDraft? her,
  }) {
    return OnboardDraft(
      since: since ?? this.since,
      him: him ?? this.him,
      her: her ?? this.her,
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

  /// Saves the draft as the couple profile, drops the demo memories so the
  /// couple starts with an empty archive, and marks onboarding done.
  /// "Nam" becomes `you` and "Nữ" `partner`, the same order as the seed
  /// couple; the app shows the two side by side either way.
  Future<void> finish() async {
    final draft = state;
    assert(draft.isComplete, 'finish() called on an incomplete draft');
    await _ref
        .read(coupleProvider.notifier)
        .replace(
          Couple(
            you: draft.him.toPartner('you'),
            partner: draft.her.toPartner('partner'),
            since: draft.since!,
          ),
        );
    // Nothing can have been added yet — onboarding runs before the shell.
    await _ref.read(memoriesProvider.notifier).clear();
    await _ref.read(lovyRepositoryProvider).setOnboarded();
  }
}

final onboardProvider =
    StateNotifierProvider.autoDispose<OnboardNotifier, OnboardDraft>((ref) {
      return OnboardNotifier(ref);
    });
