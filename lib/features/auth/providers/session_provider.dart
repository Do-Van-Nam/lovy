import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/network_providers.dart';
import '../../../data/models/me.dart';
import '../../../data/repositories/auth_repository.dart';

enum SessionStatus { unknown, signedOut, signedIn }

/// Who is signed in, if anyone.
@immutable
class SessionState {
  const SessionState._(this.status, this.me);

  const SessionState.unknown() : this._(SessionStatus.unknown, null);
  const SessionState.signedOut() : this._(SessionStatus.signedOut, null);
  const SessionState.signedIn(Me me) : this._(SessionStatus.signedIn, me);

  final SessionStatus status;
  final Me? me;

  bool get isSignedIn => status == SessionStatus.signedIn;
}

class SessionNotifier extends StateNotifier<SessionState> {
  SessionNotifier(this._ref) : super(const SessionState.unknown()) {
    // A refresh the server refuses (expired, revoked, reused) lands here
    // from any request, wherever the user is.
    _ref.read(apiClientProvider).onSessionExpired = () {
      if (mounted) state = const SessionState.signedOut();
    };
  }

  final Ref _ref;

  AuthRepository get _auth => _ref.read(authRepositoryProvider);

  /// Restores the stored session at launch. Throws [ApiException] when the
  /// server cannot be reached, so the splash can offer a retry instead of
  /// signing the user out for being offline.
  Future<SessionState> restore() async {
    if (!await _auth.hasSession()) {
      return state = const SessionState.signedOut();
    }
    try {
      return state = SessionState.signedIn(await _auth.fetchMe());
    } on ApiException catch (e) {
      if (e.status == 401 || e.code == ApiErrorCode.unauthenticated) {
        await _auth.signOut();
        return state = const SessionState.signedOut();
      }
      rethrow;
    }
  }

  /// Called by the login screen once the API session exists.
  void signedIn(Me me) => state = SessionState.signedIn(me);

  /// Keeps `coupleId` in step after creating, joining or leaving a couple.
  void setCoupleId(String? coupleId) {
    final me = state.me;
    if (me != null) state = SessionState.signedIn(me.withCoupleId(coupleId));
  }

  Future<void> signOut() async {
    await _auth.signOut();
    state = const SessionState.signedOut();
  }

  /// After the account was deleted (the repository already cleared the
  /// local session).
  void markSignedOut() => state = const SessionState.signedOut();
}

final sessionProvider =
    StateNotifierProvider<SessionNotifier, SessionState>((ref) {
  return SessionNotifier(ref);
});

/// The signed-in user's id; per-user state rebuilds when it changes, so
/// nothing leaks from one account into the next.
final sessionUserIdProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider.select((s) => s.me?.id)),
);
