import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/network_providers.dart';
import '../../core/network/token_store.dart';
import '../models/me.dart';

/// The user backed out of a provider's sign-in screen: not an error.
class AuthCancelled implements Exception {
  const AuthCancelled();
}

/// A Firebase-side failure, reduced to a code the UI can localize
/// (`wrong-password`, `email-already-in-use`, `network-request-failed`…).
class AuthFailure implements Exception {
  const AuthFailure(this.code);
  final String code;

  @override
  String toString() => 'AuthFailure($code)';
}

/// Signs in with Firebase (Google, Facebook, email/password) and trades the
/// Firebase ID token for a Lovy API session (`POST /auth/firebase`).
class AuthRepository {
  AuthRepository(this._api, this._tokens);

  final ApiClient _api;
  final TokenStore _tokens;

  FirebaseAuth get _firebase => FirebaseAuth.instance;

  Future<void>? _googleReady;

  /// Whether an API session is stored (it may still need a refresh).
  Future<bool> hasSession() async {
    final tokens = await _tokens.read();
    return tokens != null && tokens.refreshValid(DateTime.now());
  }

  Future<Me> fetchMe() async =>
      Me.fromJson(await _api.get('/me') as Map<String, dynamic>);

  // ---- providers ---------------------------------------------------------

  Future<Me> signInWithGoogle({String? locale}) async {
    // google_sign_in 7 reads the client ids from the native config:
    // GoogleService-Info.plist on iOS, `default_web_client_id` (generated
    // from google-services.json) as the server client id on Android.
    await (_googleReady ??= GoogleSignIn.instance.initialize());
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        throw const AuthCancelled();
      }
      debugPrint('Google sign-in failed: ${e.code} ${e.description}');
      throw const AuthFailure('google-sign-in-failed');
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) throw const AuthFailure('google-sign-in-failed');
    return _withFirebase(
      () => _firebase.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      ),
      locale: locale,
    );
  }

  Future<Me> signInWithFacebook({String? locale}) async {
    // iOS may hand back a Limited Login token (an OIDC id token) instead of
    // a classic access token; Firebase then needs the raw nonce.
    final rawNonce = _nonce();
    final result = await FacebookAuth.instance.login(
      permissions: const ['email', 'public_profile'],
      loginTracking: LoginTracking.enabled,
      nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
    );
    switch (result.status) {
      case LoginStatus.success:
        break;
      case LoginStatus.cancelled:
      case LoginStatus.operationInProgress:
        throw const AuthCancelled();
      case LoginStatus.failed:
        debugPrint('Facebook sign-in failed: ${result.message}');
        throw const AuthFailure('facebook-sign-in-failed');
    }
    final token = result.accessToken;
    if (token == null) throw const AuthFailure('facebook-sign-in-failed');
    final credential = token.type == AccessTokenType.limited
        ? OAuthProvider('facebook.com').credential(
            idToken: token.tokenString,
            rawNonce: rawNonce,
          )
        : FacebookAuthProvider.credential(token.tokenString);
    return _withFirebase(
      () => _firebase.signInWithCredential(credential),
      locale: locale,
    );
  }

  Future<Me> signInWithEmail(
    String email,
    String password, {
    String? locale,
  }) =>
      _withFirebase(
        () => _firebase.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        ),
        locale: locale,
      );

  /// Creates the Firebase account and mails the verification link. The API
  /// only accepts verified email accounts, so this always ends with
  /// [ApiErrorCode.emailNotVerified] for the UI to handle; the user stays
  /// signed in to Firebase so [continueAfterVerification] can finish.
  Future<void> signUpWithEmail(String email, String password) async {
    try {
      final cred = await _firebase.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    }
  }

  /// Retries the API login once the user has clicked the email link.
  Future<Me> continueAfterVerification({String? locale}) async {
    final user = _firebase.currentUser;
    if (user == null) throw const AuthFailure('user-not-found');
    try {
      await user.reload();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    }
    final fresh = _firebase.currentUser!;
    if (!fresh.emailVerified) {
      throw const ApiException(
        code: ApiErrorCode.emailNotVerified,
        status: 403,
      );
    }
    return _exchange(fresh, locale: locale);
  }

  Future<void> resendVerification() async {
    try {
      await _firebase.currentUser?.sendEmailVerification();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _firebase.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    }
  }

  // ---- session -----------------------------------------------------------

  /// Ends the API session and signs out of every provider. Never throws:
  /// the user must always be able to get back to the login screen.
  Future<void> signOut() async {
    final tokens = await _tokens.read();
    if (tokens != null) {
      try {
        await _api.post(
          '/auth/logout',
          body: {'refreshToken': tokens.refreshToken},
          public: true,
        );
      } catch (_) {
        // Offline or already revoked: forgetting the tokens is enough.
      }
    }
    await _tokens.clear();
    await _signOutProviders();
  }

  /// Deletes the account on the server, then clears everything locally.
  Future<void> deleteAccount() async {
    await _api.delete('/me');
    await _tokens.clear();
    await _signOutProviders();
  }

  Future<void> _signOutProviders() async {
    try {
      await _firebase.signOut();
    } catch (_) {}
    try {
      if (_googleReady != null) await GoogleSignIn.instance.signOut();
    } catch (_) {}
    try {
      await FacebookAuth.instance.logOut();
    } catch (_) {}
  }

  // ---- helpers -----------------------------------------------------------

  Future<Me> _withFirebase(
    Future<UserCredential> Function() signIn, {
    String? locale,
  }) async {
    final UserCredential cred;
    try {
      cred = await signIn();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    }
    final user = cred.user;
    if (user == null) throw const AuthFailure('user-not-found');
    return _exchange(user, locale: locale);
  }

  Future<Me> _exchange(User user, {String? locale}) async {
    final idToken = await user.getIdToken(true);
    if (idToken == null) throw const AuthFailure('user-token-expired');
    final res = await _api.post(
      '/auth/firebase',
      body: {
        'idToken': idToken,
        if (locale == 'vi' || locale == 'en') 'locale': locale,
      },
      public: true,
    ) as Map<String, dynamic>;
    await _tokens.save(AuthTokens.fromJson(res));
    return Me.fromJson(res['user'] as Map<String, dynamic>);
  }

  static String _nonce([int length = 32]) {
    const chars =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)])
        .join();
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStoreProvider),
  );
});
