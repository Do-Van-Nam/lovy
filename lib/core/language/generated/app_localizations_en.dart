// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Lovy';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDone => 'Done';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonShare => 'Share';

  @override
  String get commonBack => 'Back';

  @override
  String get commonEdit => 'Edit';

  @override
  String commonPhotos(int count) {
    return '$count photos';
  }

  @override
  String get homeTogether => 'together';

  @override
  String get homeCounterLabel => 'Days together';

  @override
  String homeCounterSince(String date) {
    return 'since $date';
  }

  @override
  String homeMilestone(int years, int days) {
    return '♥ $years years — $days days to go';
  }

  @override
  String homeMessageHint(String name) {
    return 'Message $name…';
  }

  @override
  String homeMessageSent(String name) {
    return 'Sent to $name';
  }

  @override
  String homeReactionSent(String emoji) {
    return 'Sent $emoji';
  }

  @override
  String homeAgeLine(int age, String date) {
    return '$age years old · $date';
  }

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeNoNotifications => 'No new notifications';

  @override
  String cameraSendTo(String name) {
    return 'Send to $name';
  }

  @override
  String get cameraCaptionHint => 'Add a caption…';

  @override
  String get cameraDefaultCaption => 'Missing you 💗';

  @override
  String cameraHint(String name) {
    return 'The photo shows up right on $name screen';
  }

  @override
  String get cameraModePhoto => 'Photo';

  @override
  String get cameraModeVideo => '5s video';

  @override
  String get cameraFlash => 'Flash';

  @override
  String get cameraFlip => 'Flip camera';

  @override
  String get cameraGallery => 'Gallery';

  @override
  String get cameraClose => 'Close';

  @override
  String cameraSent(String name) {
    return 'Sent to $name';
  }

  @override
  String get cameraEmpty => 'Pick a photo to send';

  @override
  String get cameraPermissionDenied =>
      'Lovy can\'t use the camera yet. Turn on camera access in Settings.';

  @override
  String get cameraUnavailable => 'Couldn\'t open the camera on this device';

  @override
  String get cameraFlashUnavailable => 'This camera has no flash';

  @override
  String get cameraCaptureFailed => 'Couldn\'t take the photo, try again';

  @override
  String get onboardWelcomeTitle => 'Welcome to Lovy';

  @override
  String get onboardWelcomeBody =>
      'A home for every day you spend together — your photos and memories, just for two.';

  @override
  String get onboardStart => 'Get started';

  @override
  String get onboardNext => 'Continue';

  @override
  String get onboardFinish => 'Finish';

  @override
  String get onboardSinceTitle => 'When did your love story begin?';

  @override
  String get onboardSinceBody =>
      'Lovy will count every day together from then on.';

  @override
  String get onboardSincePick => 'Pick a date';

  @override
  String onboardSinceDays(String count) {
    return '$count days together';
  }

  @override
  String get onboardCoupleTitle => 'Tell us about you two';

  @override
  String get onboardCoupleBody =>
      'Names, nicknames and birthdays show up on your home screen.';

  @override
  String get onboardHim => 'Him';

  @override
  String get onboardHer => 'Her';

  @override
  String get onboardAddAvatar => 'Add a photo';

  @override
  String get onboardBirthdayPick => 'Pick a birthday';

  @override
  String get onboardNameRequired => 'Enter a name';

  @override
  String get onboardBirthdayRequired => 'Pick a birthday';

  @override
  String get onboardCoupleIncomplete =>
      'Add both names and birthdays to continue';

  @override
  String get memoriesTitle => 'Memories';

  @override
  String memoriesMoments(int count) {
    return '$count moments';
  }

  @override
  String get memoriesTabGrid => 'Grid';

  @override
  String get memoriesTabCalendar => 'Calendar';

  @override
  String get memoriesCreate => 'New memory';

  @override
  String get memoriesStatPhotos => 'photos';

  @override
  String get memoriesStatMonths => 'months';

  @override
  String get memoriesEmptyTitle => 'No memories yet';

  @override
  String get memoriesEmptyDesc =>
      'Take a photo or create your first memory together.';

  @override
  String memoriesPhotoBy(String names, int count) {
    return '$names · $count photos';
  }

  @override
  String get memoriesDayPick => 'Memories on this day';

  @override
  String get memoryDetailTitle => 'Memory';

  @override
  String get memoryEditTitle => 'Edit memory';

  @override
  String get memoryCreateTitle => 'New memory';

  @override
  String get memoryFieldName => 'Memory name';

  @override
  String get memoryFieldNote => 'Note';

  @override
  String get memoryFieldDate => 'Date';

  @override
  String get memoryFieldPhotos => 'Selected photos';

  @override
  String get memoryChangeCover => 'Change cover';

  @override
  String get memorySave => 'Save memory';

  @override
  String get memoryDelete => 'Delete memory';

  @override
  String get memoryDeleteConfirm => 'Delete this memory?';

  @override
  String get memoryDeleteConfirmDesc =>
      'Its photos and note will be permanently removed.';

  @override
  String get memoryNoteHint => 'What made that day special?';

  @override
  String get memoryNameHint => 'Name this memory';

  @override
  String get memoryNeedPhoto => 'Pick at least one photo';

  @override
  String get memoryAddPhotos => 'Add photos';

  @override
  String get profileSheetTitle => 'Edit profile';

  @override
  String get profileSheetSubtitle => 'This shows on your shared home screen';

  @override
  String get profileChangeAvatar => 'Change photo';

  @override
  String get profileFieldName => 'Name';

  @override
  String get profileFieldNickname => 'Nickname';

  @override
  String get profileFieldBirthday => 'Birthday';

  @override
  String get profileFieldZodiac => 'Star sign';

  @override
  String get profileSaveChanges => 'Save changes';

  @override
  String get counterSheetTitle => 'Days together';

  @override
  String get counterSheetSubtitle =>
      'Pick your start date and Lovy counts the days';

  @override
  String counterDaysSince(String date) {
    return 'days since $date';
  }

  @override
  String get counterFieldStart => 'Start date';

  @override
  String get counterFieldLabel => 'Display label';

  @override
  String get counterFieldReminder => 'Yearly anniversary reminder';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsGeneral => 'General';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageDescVi => 'Vietnamese is on';

  @override
  String get settingsLanguageDescEn => 'English is on';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsWidget => 'Home screen widget';

  @override
  String get settingsWidgetDesc => 'Pin the newest photo to your home screen';

  @override
  String get settingsTheme => 'Dark mode';

  @override
  String get settingsThemeDesc => 'Switch between the light and dark look';

  @override
  String get settingsLogout => 'Log out';

  @override
  String get settingsOpen => 'Settings';

  @override
  String get zodiacAries => 'Aries';

  @override
  String get zodiacTaurus => 'Taurus';

  @override
  String get zodiacGemini => 'Gemini';

  @override
  String get zodiacCancer => 'Cancer';

  @override
  String get zodiacLeo => 'Leo';

  @override
  String get zodiacVirgo => 'Virgo';

  @override
  String get zodiacLibra => 'Libra';

  @override
  String get zodiacScorpio => 'Scorpio';

  @override
  String get zodiacSagittarius => 'Sagittarius';

  @override
  String get zodiacCapricorn => 'Capricorn';

  @override
  String get zodiacAquarius => 'Aquarius';

  @override
  String get zodiacPisces => 'Pisces';

  @override
  String get commonRetry => 'Try again';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork =>
      'Can\'t reach the server. Check your connection and try again.';

  @override
  String get errorSessionExpired =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get errorPhotoTooLarge => 'That photo is too large (15 MB max).';

  @override
  String get errorInvalidInput =>
      'Some details aren\'t valid. Please check and try again.';

  @override
  String get authTitle => 'Keep every day together';

  @override
  String get authSubtitle =>
      'Sign in to keep your memories together, on every device.';

  @override
  String get authWithGoogle => 'Continue with Google';

  @override
  String get authWithFacebook => 'Continue with Facebook';

  @override
  String get authWithEmail => 'Use email';

  @override
  String get authEmailSignInTitle => 'Sign in';

  @override
  String get authEmailSignUpTitle => 'Create account';

  @override
  String get authFieldEmail => 'Email';

  @override
  String get authFieldEmailHint => 'you@email.com';

  @override
  String get authFieldPassword => 'Password';

  @override
  String get authSignIn => 'Sign in';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authNoAccount => 'No account yet? Sign up';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authResetTitle => 'Reset password';

  @override
  String get authResetSubtitle =>
      'Enter your email and we\'ll send you a reset link.';

  @override
  String get authResetSend => 'Send link';

  @override
  String authResetSent(String email) {
    return 'We sent a reset link to $email.';
  }

  @override
  String get authVerifyTitle => 'Verify your email';

  @override
  String authVerifySubtitle(String email) {
    return 'We sent a verification link to $email. Open it, then come back here.';
  }

  @override
  String get authVerifyDone => 'I\'ve verified';

  @override
  String get authVerifyResend => 'Resend email';

  @override
  String get authVerifyResent => 'Verification email sent again.';

  @override
  String get authEmailNotVerified =>
      'Your email isn\'t verified yet. Open the link in your inbox and try again.';

  @override
  String get authErrorWrongCredentials => 'Wrong email or password.';

  @override
  String get authErrorInvalidEmail => 'That email doesn\'t look right.';

  @override
  String get authErrorPasswordRequired => 'Enter your password.';

  @override
  String get authErrorWeakPassword => 'Use at least 6 characters.';

  @override
  String get authErrorEmailInUse =>
      'That email already has an account. Sign in instead.';

  @override
  String get authErrorUserDisabled => 'This account has been disabled.';

  @override
  String get authErrorProviderDisabled =>
      'This sign-in method isn\'t available.';

  @override
  String get authErrorAccountExists =>
      'This email already signs in another way. Use that method instead.';

  @override
  String get authErrorSignInFailed => 'Couldn\'t sign in. Please try again.';

  @override
  String get onboardHaveCode => 'Partner already on Lovy? Enter code';

  @override
  String get onboardThisIsMe => 'That\'s me';

  @override
  String get onboardMarkAsMe => 'This is me';

  @override
  String get coupleSection => 'Couple';

  @override
  String get coupleSectionFootnote =>
      'Send your code to your partner so you can share memories.';

  @override
  String get coupleYourCode => 'Your code';

  @override
  String get coupleYourCodeDesc => 'Tap to copy';

  @override
  String get coupleCodeCopied => 'Code copied.';

  @override
  String get coupleShareCode => 'Share code';

  @override
  String coupleShareMessage(String code) {
    return 'Let\'s keep our memories together on Lovy! Open the app and enter this code: $code';
  }

  @override
  String get coupleEnterCode => 'Enter partner\'s code';

  @override
  String get coupleEnterCodeDesc => 'Link to the couple your partner set up';

  @override
  String get coupleNewCode => 'New code';

  @override
  String couplePairedWith(String name) {
    return 'Linked with $name';
  }

  @override
  String get couplePairedDesc => 'You both see and add memories';

  @override
  String coupleJoined(String name) {
    return 'You\'re now linked with $name!';
  }

  @override
  String get coupleUnlink => 'Unlink';

  @override
  String get coupleUnlinkTitle => 'Unlink?';

  @override
  String coupleUnlinkBody(String name) {
    return 'You\'ll no longer see the memories shared with $name. They stay with your partner.';
  }

  @override
  String get coupleReset => 'Start over';

  @override
  String get coupleResetTitle => 'Start over?';

  @override
  String get coupleResetBody =>
      'Both profiles and every memory will be deleted for good.';

  @override
  String get coupleJoinTitle => 'Enter your partner\'s code';

  @override
  String get coupleJoinSubtitle =>
      'It\'s 8 characters, found in your partner\'s Settings.';

  @override
  String get coupleJoinHint => 'Letters and digits, any case';

  @override
  String get coupleJoinAction => 'Link';

  @override
  String get coupleJoinReplaceTitle => 'Replace your current profile?';

  @override
  String coupleJoinReplaceBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The profile you set up and its $count memories will be deleted and replaced by your partner\'s.',
      one:
          'The profile you set up and its 1 memory will be deleted and replaced by your partner\'s.',
      zero: 'The profile you set up will be replaced by your partner\'s.',
    );
    return '$_temp0';
  }

  @override
  String get coupleJoinReplaceConfirm => 'Replace and link';

  @override
  String get coupleErrorCodeInvalid => 'That code is wrong or has expired.';

  @override
  String get coupleErrorFull => 'That couple already has two people.';

  @override
  String get coupleErrorAlreadyPaired =>
      'You\'re already linked with someone. Unlink first.';

  @override
  String get coupleErrorNotFound => 'Couple profile not found.';

  @override
  String get memoryErrorNotFound => 'This memory no longer exists.';

  @override
  String settingsSignedInWith(String provider) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'google': 'Google',
      'facebook': 'Facebook',
      'other': 'email',
    });
    return 'Signed in with $_temp0';
  }

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountTitle => 'Delete account?';

  @override
  String get settingsDeleteAccountBody =>
      'Your account will be deleted for good. If you\'re alone in your couple, every memory goes too.';
}
