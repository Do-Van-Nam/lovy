import '../../data/repositories/auth_repository.dart';
import '../language/generated/app_localizations.dart';
import 'api_exception.dart';

/// The localized sentence to show for anything an API or sign-in call
/// threw.
String errorMessage(L l10n, Object error) {
  if (error is ApiException) {
    return switch (error.code) {
      ApiErrorCode.network => l10n.errorNetwork,
      ApiErrorCode.unauthenticated ||
      ApiErrorCode.refreshTokenReused =>
        l10n.errorSessionExpired,
      ApiErrorCode.rateLimited => l10n.errorRateLimited,
      ApiErrorCode.payloadTooLarge => l10n.errorPhotoTooLarge,
      ApiErrorCode.emailNotVerified => l10n.authEmailNotVerified,
      ApiErrorCode.authProviderNotAllowed => l10n.authErrorProviderDisabled,
      ApiErrorCode.firebaseTokenInvalid => l10n.authErrorSignInFailed,
      ApiErrorCode.inviteCodeInvalid => l10n.coupleErrorCodeInvalid,
      ApiErrorCode.coupleFull => l10n.coupleErrorFull,
      ApiErrorCode.alreadyInCouple => l10n.coupleErrorAlreadyPaired,
      ApiErrorCode.coupleNotFound => l10n.coupleErrorNotFound,
      ApiErrorCode.memoryNotFound => l10n.memoryErrorNotFound,
      ApiErrorCode.validationFailed => l10n.errorInvalidInput,
      _ => l10n.errorGeneric,
    };
  }
  if (error is AuthFailure) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'INVALID_LOGIN_CREDENTIALS' =>
        l10n.authErrorWrongCredentials,
      'invalid-email' => l10n.authErrorInvalidEmail,
      'email-already-in-use' => l10n.authErrorEmailInUse,
      'weak-password' => l10n.authErrorWeakPassword,
      'user-disabled' => l10n.authErrorUserDisabled,
      'too-many-requests' => l10n.errorRateLimited,
      'network-request-failed' => l10n.errorNetwork,
      'operation-not-allowed' => l10n.authErrorProviderDisabled,
      'account-exists-with-different-credential' =>
        l10n.authErrorAccountExists,
      _ => l10n.authErrorSignInFailed,
    };
  }
  return l10n.errorGeneric;
}
