import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/couple.dart';
import '../../../data/models/partner.dart';
import '../../../data/repositories/lovy_repository.dart';
import 'app_providers.dart';

final lovyRepositoryProvider = Provider<LovyRepository>((ref) {
  return LovyRepository(ref.watch(sharedPreferencesProvider));
});

/// The couple profile behind the home header, partner card and the
/// "ngày bên nhau" counter.
class CoupleNotifier extends StateNotifier<Couple> {
  CoupleNotifier(this._repo) : super(_repo.loadCouple());

  final LovyRepository _repo;

  Future<void> _commit(Couple next) async {
    state = next;
    await _repo.saveCouple(next);
  }

  /// Swaps in a whole new profile, as onboarding does.
  Future<void> replace(Couple couple) => _commit(couple);

  Future<void> updatePartner(Partner partner) {
    final isYou = partner.id == state.you.id;
    return _commit(
      isYou ? state.copyWith(you: partner) : state.copyWith(partner: partner),
    );
  }

  Future<void> setSince(DateTime since) =>
      _commit(state.copyWith(since: since));

  Future<void> setCounterLabel(String label) =>
      _commit(state.copyWith(counterLabel: label));

  Future<void> setAnniversaryReminder(bool value) =>
      _commit(state.copyWith(anniversaryReminder: value));
}

final coupleProvider =
    StateNotifierProvider<CoupleNotifier, Couple>((ref) {
  return CoupleNotifier(ref.watch(lovyRepositoryProvider));
});
