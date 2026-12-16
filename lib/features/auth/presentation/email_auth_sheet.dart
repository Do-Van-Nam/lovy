import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/error_messages.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../data/models/me.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../shell/providers/app_providers.dart';

enum _Mode { signIn, signUp, reset, verify }

/// Email/password sign-in, sign-up (with email verification) and password
/// reset. Pops with the signed-in [Me], or null if dismissed.
class EmailAuthSheet extends ConsumerStatefulWidget {
  const EmailAuthSheet({super.key});

  static Future<Me?> show(BuildContext context, WidgetRef ref) {
    return LovyBottomSheet.show<Me>(
      context: context,
      builder: (_) => const EmailAuthSheet(),
      onVisibilityChanged: (open) =>
          ref.read(sheetOpenProvider.notifier).state = open,
    );
  }

  @override
  ConsumerState<EmailAuthSheet> createState() => _EmailAuthSheetState();
}

class _EmailAuthSheetState extends ConsumerState<EmailAuthSheet> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  _Mode _mode = _Mode.signIn;
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  /// Positive feedback (reset link sent, verification resent).
  String? _info;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  String get _locale => ref.read(localeProvider).languageCode;
  AuthRepository get _auth => ref.read(authRepositoryProvider);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _switch(_Mode mode) => setState(() {
        _mode = mode;
        _error = null;
        _info = null;
      });

  String? _validate() {
    final l10n = context.l10n;
    if (!_emailPattern.hasMatch(_email.text.trim())) {
      return l10n.authErrorInvalidEmail;
    }
    if (_mode == _Mode.reset) return null;
    if (_mode == _Mode.signUp && _password.text.length < 6) {
      return l10n.authErrorWeakPassword;
    }
    if (_password.text.isEmpty) return l10n.authErrorPasswordRequired;
    return null;
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    try {
      await action();
    } on AuthCancelled {
      // Nothing to report.
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.code == ApiErrorCode.emailNotVerified) {
        // Signed in to Firebase but the API wants a verified address.
        setState(() => _mode = _Mode.verify);
      } else {
        setState(() => _error = errorMessage(context.l10n, e));
      }
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (_mode == _Mode.verify) return _checkVerified();
    final invalid = _validate();
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    await _run(() async {
      switch (_mode) {
        case _Mode.signIn:
          final me = await _auth.signInWithEmail(
            _email.text,
            _password.text,
            locale: _locale,
          );
          if (mounted) Navigator.of(context).pop(me);
        case _Mode.signUp:
          await _auth.signUpWithEmail(_email.text, _password.text);
          if (mounted) setState(() => _mode = _Mode.verify);
        case _Mode.reset:
          await _auth.sendPasswordReset(_email.text);
          if (mounted) {
            setState(() {
              _mode = _Mode.signIn;
              _info = context.l10n.authResetSent(_email.text.trim());
            });
          }
        case _Mode.verify:
          break;
      }
    });
  }

  Future<void> _checkVerified() => _run(() async {
        final me = await _auth.continueAfterVerification(locale: _locale);
        if (mounted) Navigator.of(context).pop(me);
      });

  Future<void> _resend() => _run(() async {
        await _auth.resendVerification();
        if (mounted) {
          setState(() => _info = context.l10n.authVerifyResent);
        }
      });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;

    final (title, subtitle, action) = switch (_mode) {
      _Mode.signIn => (l10n.authEmailSignInTitle, null, l10n.authSignIn),
      _Mode.signUp => (l10n.authEmailSignUpTitle, null, l10n.authSignUp),
      _Mode.reset => (
          l10n.authResetTitle,
          l10n.authResetSubtitle,
          l10n.authResetSend,
        ),
      _Mode.verify => (
          l10n.authVerifyTitle,
          l10n.authVerifySubtitle(_email.text.trim()),
          l10n.authVerifyDone,
        ),
    };

    return LovyBottomSheet(
      title: title,
      subtitle: subtitle,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_mode != _Mode.verify) ...[
              LovyTextField(
                controller: _email,
                label: l10n.authFieldEmail,
                hintText: l10n.authFieldEmailHint,
                size: LovyFieldSize.sm,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: _mode == _Mode.reset
                    ? TextInputAction.done
                    : TextInputAction.next,
                onSubmitted: _mode == _Mode.reset ? (_) => _submit() : null,
              ),
              if (_mode != _Mode.reset) ...[
                SizedBox(height: LovySpace.s3),
                LovyTextField(
                  controller: _password,
                  label: l10n.authFieldPassword,
                  size: LovyFieldSize.sm,
                  obscureText: _obscure,
                  autofillHints: [
                    _mode == _Mode.signUp
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  endAdornment: GestureDetector(
                    onTap: () => setState(() => _obscure = !_obscure),
                    child: Icon(
                      _obscure
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: c.textTertiary,
                    ),
                  ),
                ),
              ],
              SizedBox(height: LovySpace.s4),
            ],
            if (_error != null || _info != null) ...[
              Text(
                _error ?? _info!,
                textAlign: TextAlign.center,
                style: LovyType.footnote.copyWith(
                  color: _error != null ? c.danger : c.textSecondary,
                ),
              ),
              SizedBox(height: LovySpace.s4),
            ],
            LovyButton(
              label: action,
              size: LovyButtonSize.lg,
              block: true,
              loading: _busy,
              onPressed: _submit,
            ),
            SizedBox(height: LovySpace.s2),
            ...switch (_mode) {
              _Mode.signIn => [
                  LovyButton(
                    label: l10n.authForgotPassword,
                    variant: LovyButtonVariant.ghost,
                    block: true,
                    onPressed: _busy ? null : () => _switch(_Mode.reset),
                  ),
                  LovyButton(
                    label: l10n.authNoAccount,
                    variant: LovyButtonVariant.ghost,
                    block: true,
                    onPressed: _busy ? null : () => _switch(_Mode.signUp),
                  ),
                ],
              _Mode.signUp || _Mode.reset => [
                  LovyButton(
                    label: l10n.authHaveAccount,
                    variant: LovyButtonVariant.ghost,
                    block: true,
                    onPressed: _busy ? null : () => _switch(_Mode.signIn),
                  ),
                ],
              _Mode.verify => [
                  LovyButton(
                    label: l10n.authVerifyResend,
                    variant: LovyButtonVariant.ghost,
                    block: true,
                    onPressed: _busy ? null : _resend,
                  ),
                ],
            },
          ],
        ),
      ),
    );
  }
}
