import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../shell/providers/app_providers.dart';

/// "Cài đặt" — language, notifications, widget, dark mode and log out.
class SettingsSheet extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l10n = context.l10n;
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
              LovyListRow(
                label: l10n.settingsLogout,
                icon: const Icon(Icons.logout_rounded),
                danger: true,
                chevron: false,
                onTap: () => Navigator.of(context).pop(),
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
