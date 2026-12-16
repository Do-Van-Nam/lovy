import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/network/error_messages.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../data/models/couple.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../auth/providers/session_provider.dart';
import '../../couple/presentation/join_couple_sheet.dart';
import '../../shell/providers/app_providers.dart';
import '../../shell/providers/couple_provider.dart';

/// "Cài đặt" — couple link (invite code / enter partner's code / unlink),
/// language, notifications, widget, dark mode, log out and account
/// deletion.
class SettingsSheet extends ConsumerStatefulWidget {
  const SettingsSheet({super.key});

  static Future<void> show(BuildContext context, WidgetRef ref) {
    return LovyBottomSheet.show<void>(
      context: context,
      builder: (_) => const SettingsSheet(),
      onVisibilityChanged: (open) =>
          ref.read(sheetOpenProvider.notifier).state = open,
    );
  }

  @override
  ConsumerState<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends ConsumerState<SettingsSheet> {
  /// Which action is running, to show one spinner and block the rest.
  String? _busy;
  String? _error;
  String? _info;

  @override
  void initState() {
    super.initState();
    // Pick up a partner who joined since the couple was last loaded.
    Future.microtask(() async {
      try {
        await ref.read(coupleProvider.notifier).load();
      } catch (_) {
        // Offline: the cached couple is fine for this sheet.
      }
    });
  }

  Future<void> _run(String id, Future<void> Function() action) async {
    if (_busy != null) return;
    setState(() {
      _busy = id;
      _error = null;
      _info = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = errorMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String body,
    required String action,
  }) async {
    final c = context.c;
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface2,
        title: Text(
          title,
          style: LovyType.title3.copyWith(color: c.textPrimary),
        ),
        content: Text(
          body,
          style: LovyType.callout.copyWith(color: c.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              l10n.commonCancel,
              style: TextStyle(color: c.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action, style: TextStyle(color: c.danger)),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  void _copyCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    setState(() => _info = context.l10n.coupleCodeCopied);
  }

  void _shareCode(String code) {
    SharePlus.instance.share(
      ShareParams(text: context.l10n.coupleShareMessage(code)),
    );
  }

  Future<void> _regenerate() => _run(
        'regenerate',
        () => ref.read(coupleProvider.notifier).regenerateInviteCode(),
      );

  Future<void> _enterCode() async {
    final joined = await JoinCoupleSheet.show(context, ref);
    if (joined == true && mounted) {
      final name = ref.read(coupleProvider).partner.name;
      setState(() => _info = context.l10n.coupleJoined(name));
    }
  }

  Future<void> _leave(Couple couple) async {
    final l10n = context.l10n;
    final ok = await _confirm(
      title: couple.paired ? l10n.coupleUnlinkTitle : l10n.coupleResetTitle,
      body: couple.paired
          ? l10n.coupleUnlinkBody(couple.partner.name)
          : l10n.coupleResetBody,
      action: couple.paired ? l10n.coupleUnlink : l10n.coupleReset,
    );
    if (!ok || !mounted) return;
    await _run('leave', () async {
      await ref.read(coupleProvider.notifier).leave();
      if (!mounted) return;
      final router = GoRouter.of(context);
      Navigator.of(context).pop();
      router.go(Routes.onboard);
    });
  }

  Future<void> _logout() async {
    // Close the sheet first: on sign-out the router swaps every page for
    // the login screen.
    final session = ref.read(sessionProvider.notifier);
    Navigator.of(context).pop();
    await session.signOut();
  }

  Future<void> _deleteAccount() async {
    final l10n = context.l10n;
    final ok = await _confirm(
      title: l10n.settingsDeleteAccountTitle,
      body: l10n.settingsDeleteAccountBody,
      action: l10n.settingsDeleteAccount,
    );
    if (!ok || !mounted) return;
    final session = ref.read(sessionProvider.notifier);
    await _run('delete', () async {
      await ref.read(authRepositoryProvider).deleteAccount();
      if (mounted) Navigator.of(context).pop();
      session.markSignedOut();
    });
  }

  Widget _spinnerOr(String id, Widget? other) {
    if (_busy != id) return other ?? const SizedBox.shrink();
    return SizedBox.square(
      dimension: 18.sp,
      child: CircularProgressIndicator(strokeWidth: 2, color: context.c.accent),
    );
  }

  List<Widget> _coupleRows(Couple couple) {
    final c = context.c;
    final l10n = context.l10n;

    if (couple.paired) {
      return [
        LovyListRow(
          label: l10n.couplePairedWith(couple.partner.name),
          description: l10n.couplePairedDesc,
          icon: const Icon(Icons.favorite_rounded),
          chevron: false,
          trailing: LovyAvatar(
            src: couple.partner.avatar,
            name: couple.partner.name,
            size: LovyAvatarSize.sm,
            ring: LovyAvatarRing.none,
          ),
        ),
        LovyListRow(
          label: l10n.coupleUnlink,
          icon: const Icon(Icons.link_off_rounded),
          danger: true,
          chevron: false,
          trailing: _spinnerOr('leave', null),
          onTap: _busy == null ? () => _leave(couple) : null,
        ),
      ];
    }

    final code = couple.inviteCode;
    return [
      if (code != null)
        LovyListRow(
          label: l10n.coupleYourCode,
          description: l10n.coupleYourCodeDesc,
          icon: const Icon(Icons.qr_code_rounded),
          chevron: false,
          trailing: _busy == 'regenerate'
              ? _spinnerOr('regenerate', null)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      code,
                      style: TextStyle(
                        fontFamily: LovyType.family,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5.w,
                        color: c.accent,
                      ),
                    ),
                    SizedBox(width: LovySpace.s2),
                    Icon(Icons.copy_rounded, size: 18.sp, color: c.textTertiary),
                  ],
                ),
          onTap: () => _copyCode(code),
        ),
      if (code != null)
        LovyListRow(
          label: l10n.coupleShareCode,
          icon: const Icon(Icons.ios_share_rounded),
          onTap: () => _shareCode(code),
        ),
      LovyListRow(
        label: l10n.coupleEnterCode,
        description: l10n.coupleEnterCodeDesc,
        icon: const Icon(Icons.link_rounded),
        onTap: _busy == null ? _enterCode : null,
      ),
      LovyListRow(
        label: l10n.coupleNewCode,
        icon: const Icon(Icons.refresh_rounded),
        chevron: false,
        onTap: _busy == null ? _regenerate : null,
      ),
      LovyListRow(
        label: l10n.coupleReset,
        icon: const Icon(Icons.restart_alt_rounded),
        danger: true,
        chevron: false,
        trailing: _spinnerOr('leave', null),
        onTap: _busy == null ? () => _leave(couple) : null,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;
    final couple = ref.watch(coupleProvider);
    final me = ref.watch(sessionProvider).me;
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final notifications = ref.watch(notificationsProvider);
    final isEnglish = locale.languageCode == 'en';

    return LovyBottomSheet(
      title: l10n.settingsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (couple.id.isNotEmpty) ...[
            LovyListSection(
              title: l10n.coupleSection,
              footnote: couple.paired ? null : l10n.coupleSectionFootnote,
              children: _coupleRows(couple),
            ),
            SizedBox(height: LovySpace.s4),
          ],
          if (_error != null || _info != null) ...[
            Text(
              _error ?? _info!,
              textAlign: TextAlign.center,
              style: LovyType.footnote.copyWith(
                color: _error != null ? c.danger : c.accent,
              ),
            ),
            SizedBox(height: LovySpace.s4),
          ],
          LovyListSection(
            title: l10n.settingsGeneral,
            children: [
              LovyListRow(
                label: l10n.settingsLanguage,
                description: isEnglish
                    ? l10n.settingsLanguageDescEn
                    : l10n.settingsLanguageDescVi,
                icon: const Icon(Icons.language_rounded),
                chevron: false,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isEnglish ? 'EN' : 'VI',
                      style: TextStyle(
                        fontFamily: LovyType.family,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                        color: c.textTertiary,
                      ),
                    ),
                    SizedBox(width: LovySpace.s2),
                    LovyToggle(
                      value: isEnglish,
                      onChanged: (v) =>
                          ref.read(localeProvider.notifier).setEnglish(v),
                    ),
                  ],
                ),
              ),
              LovyListRow(
                label: l10n.settingsTheme,
                description: l10n.settingsThemeDesc,
                icon: const Icon(Icons.dark_mode_rounded),
                chevron: false,
                trailing: LovyToggle(
                  value: themeMode == ThemeMode.dark,
                  onChanged: (v) => ref
                      .read(themeModeProvider.notifier)
                      .set(v ? ThemeMode.dark : ThemeMode.light),
                ),
              ),
              LovyListRow(
                label: l10n.settingsNotifications,
                chevron: false,
                trailing: LovyToggle(
                  value: notifications,
                  onChanged: (v) =>
                      ref.read(notificationsProvider.notifier).set(v),
                ),
              ),
              LovyListRow(
                label: l10n.settingsWidget,
                description: l10n.settingsWidgetDesc,
                onTap: () {},
              ),
            ],
          ),
          SizedBox(height: LovySpace.s4),
          LovyListSection(
            title: l10n.settingsAccount,
            children: [
              if (me?.email != null)
                LovyListRow(
                  label: me!.email!,
                  description: l10n.settingsSignedInWith(me.provider),
                  icon: const Icon(Icons.person_rounded),
                  chevron: false,
                ),
              LovyListRow(
                label: l10n.settingsLogout,
                icon: const Icon(Icons.logout_rounded),
                danger: true,
                chevron: false,
                onTap: _busy == null ? _logout : null,
              ),
              LovyListRow(
                label: l10n.settingsDeleteAccount,
                icon: const Icon(Icons.delete_forever_rounded),
                danger: true,
                chevron: false,
                trailing: _spinnerOr('delete', null),
                onTap: _busy == null ? _deleteAccount : null,
              ),
            ],
          ),
          SizedBox(height: LovySpace.s4),
          LovyButton(
            label: l10n.commonDone,
            variant: LovyButtonVariant.secondary,
            size: LovyButtonSize.lg,
            block: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
