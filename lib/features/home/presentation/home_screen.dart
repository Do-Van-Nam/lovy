import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../memories/providers/memories_provider.dart';
import '../../settings/presentation/counter_sheet.dart';
import '../../settings/presentation/profile_sheet.dart';
import '../../settings/presentation/settings_sheet.dart';
import '../../shell/presentation/lovy_shell.dart';
import '../../shell/providers/couple_provider.dart';
import 'widgets/day_counter_card.dart';
import 'widgets/memory_cover_card.dart';
import 'widgets/partner_card.dart';

/// The home tab: header, the day-counter + memory coverflow, the
/// partner card and the message bar.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _message = TextEditingController();
  int _page = 0;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  void _toast(String text) {
    final c = context.c;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            text,
            style: LovyType.footnote.copyWith(color: c.onAccent),
          ),
          backgroundColor: c.accent,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(LovySpace.s5, 0, LovySpace.s5, 100.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LovyRadius.pill),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;
    final couple = ref.watch(coupleProvider);
    final memories = ref.watch(memoriesProvider);
    final now = DateTime.now();

    // The coverflow leads with the day counter, then every memory.
    final cardCount = memories.length + 1;

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: LovySpace.bodyH),
            child: Row(
              children: [
                LovyIconButton(
                  icon: SvgPicture.asset(
                    'assets/icons/ic_setting.svg',
                    height: 20.sp,
                    colorFilter: ColorFilter.mode(
                      c.textPrimary,
                      BlendMode.srcIn,
                    ),
                  ),
                  size: LovyIconButtonSize.sm,
                  tooltip: l10n.settingsOpen,
                  onPressed: () => SettingsSheet.show(context, ref),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${couple.you.name.split(' ').last} & '
                        '${couple.partner.name.split(' ').last}',
                        style: TextStyle(
                          fontFamily: LovyType.family,
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        l10n.homeTogether,
                        style: TextStyle(
                          fontFamily: LovyType.family,
                          fontSize: 13.sp,
                          height: 1.2,
                          color: c.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Notifications — tam an cho den khi co backend.
                // LovyIconButton(
                //   icon: const Icon(Icons.notifications_none_rounded),
                //   size: LovyIconButtonSize.sm,
                //   tooltip: l10n.homeNotifications,
                //   onPressed: () => _toast(l10n.homeNoNotifications),
                // ),
                // Giu cho trong de title van can giua.
                SizedBox(width: 40.w),
              ],
            ),
          ),

          SizedBox(height: 14.h),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                LovySpace.bodyH,
                LovySpace.s2,
                LovySpace.bodyH,
                // Clear the floating tab bar (inset included) plus the design's
                // own gap under the last card.
                LovyShell.clearanceOf(context) + LovySpace.s10,
              ),
              children: [
                // Coverflow — bleeds past the body padding (`margin: 0 -20px`
                // in the design) so the neighbouring cards peek in from the
                // screen edges.
                SizedBox(
                  height: 318.h,
                  child: OverflowBox(
                    maxWidth: MediaQuery.sizeOf(context).width,
                    child: SizedBox(
                      width: MediaQuery.sizeOf(context).width,
                      height: 318.h,
                      child: LovyCoverflow(
                        itemCount: cardCount,
                        cardWidth: 246.w,
                        cardHeight: 318.h,
                        onPageChanged: (i) => setState(() => _page = i),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return DayCounterCard(
                              couple: couple,
                              now: now,
                              onTap: () => CounterSheet.show(context, ref),
                            );
                          }
                          final memory = memories[index - 1];
                          return MemoryCoverCard(
                            memory: memory,
                            onTap: () =>
                                context.push(Routes.memoryDetailOf(memory.id)),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: LovySpace.s2),
                LovyDots(count: cardCount, index: _page),
                SizedBox(height: 14.h),

                PartnerCard(
                  you: couple.you,
                  partner: couple.partner,
                  now: now,
                  onTapPartner: (p) => ProfileSheet.show(context, ref, p),
                ),
                SizedBox(height: 14.h),

                // LovyMessageBar(
                //   controller: _message,
                //   hintText: l10n.homeMessageHint(couple.partner.nickname),
                //   reactions: const ['💗', '🥰', '🔥'],
                //   onReact: (emoji) => _toast(l10n.homeReactionSent(emoji)),
                //   onSubmitted: (text) {
                //     if (text.trim().isEmpty) return;
                //     _message.clear();
                //     _toast(l10n.homeMessageSent(couple.partner.nickname));
                //   },
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
