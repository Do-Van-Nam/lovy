import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/network/error_messages.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../data/models/me.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../../shared/widgets/lovy_toast.dart';
import '../../shell/providers/app_providers.dart';
import '../../shell/providers/splash_provider.dart';
import '../providers/session_provider.dart';
import 'email_auth_sheet.dart';

enum _Method { google, facebook }

/// Sign in with Google, Facebook or email. New and returning users share
/// the same screen: the API creates the account on first sign-in.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  _Method? _busy;

  String get _locale => ref.read(localeProvider).languageCode;

  Future<void> _social(_Method method) async {
    if (_busy != null) return;
    setState(() => _busy = method);
    final auth = ref.read(authRepositoryProvider);
    try {
      final me = switch (method) {
        _Method.google => await auth.signInWithGoogle(locale: _locale),
        _Method.facebook => await auth.signInWithFacebook(locale: _locale),
      };
      await _land(me);
    } on AuthCancelled {
      // Backed out of the provider screen: nothing to say.
    } catch (e) {
      if (mounted) showLovyToast(context, errorMessage(context.l10n, e), error: true);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _email() async {
    final me = await EmailAuthSheet.show(context, ref);
    if (me != null) await _land(me);
  }

  /// Adopts the session, loads the couple and moves on to onboarding or
  /// home.
  Future<void> _land(Me me) async {
    ref.read(sessionProvider.notifier).signedIn(me);
    try {
      final next = await ref.read(splashProvider.notifier).landingRoute();
      if (mounted) context.go(next);
    } catch (e) {
      if (mounted) showLovyToast(context, errorMessage(context.l10n, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            LovySpace.bodyH,
            LovySpace.s4,
            LovySpace.bodyH,
            LovySpace.s4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 112.w,
                          height: 112.w,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(LovyRadius.xl),
                            boxShadow: c.glowAccent,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset(
                            'assets/splash_icon.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                        SizedBox(height: LovySpace.s8),
                        Text(
                          l10n.authTitle,
                          textAlign: TextAlign.center,
                          style:
                              LovyType.title1.copyWith(color: c.textPrimary),
                        ),
                        SizedBox(height: LovySpace.s3),
                        Text(
                          l10n.authSubtitle,
                          textAlign: TextAlign.center,
                          style:
                              LovyType.body.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              LovyButton(
                label: l10n.authWithGoogle,
                variant: LovyButtonVariant.white,
                size: LovyButtonSize.lg,
                block: true,
                startIcon: const FaIcon(FontAwesomeIcons.google),
                loading: _busy == _Method.google,
                onPressed: _busy == null ? () => _social(_Method.google) : null,
              ),
              SizedBox(height: LovySpace.s3),
              // TODO: bật lại khi app Facebook đã được đăng (Publish) trên Meta.
              // Hiện chỉ tài khoản có vai trò trong app mới đăng nhập được.
              // LovyButton(
              //   label: l10n.authWithFacebook,
              //   variant: LovyButtonVariant.secondary,
              //   size: LovyButtonSize.lg,
              //   block: true,
              //   startIcon: const FaIcon(FontAwesomeIcons.facebook),
              //   loading: _busy == _Method.facebook,
              //   onPressed:
              //       _busy == null ? () => _social(_Method.facebook) : null,
              // ),
              // SizedBox(height: LovySpace.s3),
              LovyButton(
                label: l10n.authWithEmail,
                variant: LovyButtonVariant.ghost,
                size: LovyButtonSize.lg,
                block: true,
                startIcon: const Icon(Icons.mail_outline_rounded),
                onPressed: _busy == null ? _email : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
