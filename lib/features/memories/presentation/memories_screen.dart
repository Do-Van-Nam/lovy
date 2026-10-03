import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/memory.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../../shared/widgets/lovy_image.dart';
import '../../shell/presentation/lovy_shell.dart';
import '../../shell/providers/app_providers.dart';
import '../../shell/providers/couple_provider.dart';
import '../providers/memories_provider.dart';

/// The memories tab: a photo grid or a month calendar of every saved
/// moment, switched by the two chips under the header.
class MemoriesScreen extends ConsumerWidget {
  const MemoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l10n = context.l10n;
    final memories = ref.watch(memoriesProvider);
    final tab = ref.watch(memoriesTabProvider);
    final photoCount = ref.watch(photoCountProvider);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pinned header: the title block and the tab chips stay put while
          // the content below them scrolls.
          Padding(
            padding: EdgeInsets.fromLTRB(
              LovySpace.bodyH,
              LovySpace.s2,
              LovySpace.bodyH,
              LovySpace.s4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.memoriesTitle,
                          style: TextStyle(
                            fontFamily: LovyType.family,
                            fontSize: 24.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            color: c.textPrimary,
                          ),
                        ),
                        Text(
                          l10n.memoriesMoments(photoCount),
                          style: TextStyle(
                            fontFamily: LovyType.family,
                            fontSize: 13.sp,
                            height: 1.15,
                            color: c.textTertiary,
                          ),
                        ),
                      ],
                    ),
                    LovyIconButton(
                      icon: const Icon(Icons.add_rounded),
                      size: LovyIconButtonSize.sm,
                      variant: LovyIconButtonVariant.accent,
                      tooltip: l10n.memoriesCreate,
                      onPressed: () => context.pushNamed(Routes.memoryCreate),
                    ),
                  ],
                ),
                SizedBox(height: LovySpace.s4),

                Row(
                  children: [
                    LovyChip(
                      label: l10n.memoriesTabGrid,
                      small: true,
                      startIcon: FaIcon(
                        FontAwesomeIcons.tableCells,
                        size: 14.sp,
                      ),
                      tone: tab == MemoriesTab.grid
                          ? LovyChipTone.selected
                          : LovyChipTone.neutral,
                      onTap: () => ref.read(memoriesTabProvider.notifier).state =
                          MemoriesTab.grid,
                    ),
                    SizedBox(width: LovySpace.s2),
                    LovyChip(
                      label: l10n.memoriesTabCalendar,
                      small: true,
                      startIcon: FaIcon(
                        FontAwesomeIcons.solidCalendar,
                        size: 14.sp,
                      ),
                      tone: tab == MemoriesTab.calendar
                          ? LovyChipTone.selected
                          : LovyChipTone.neutral,
                      onTap: () => ref.read(memoriesTabProvider.notifier).state =
                          MemoriesTab.calendar,
                    ),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                LovySpace.bodyH,
                0,
                LovySpace.bodyH,
                // Clear the floating tab bar (inset included) plus a little
                // air under the last row of the grid.
                LovyShell.clearanceOf(context) + LovySpace.s4,
              ),
              children: [
                if (memories.isEmpty)
                  LovyEmptyState(
                    icon: Icons.photo_library_outlined,
                    title: l10n.memoriesEmptyTitle,
                    description: l10n.memoriesEmptyDesc,
                    action: LovyButton(
                      label: l10n.memoriesCreate,
                      onPressed: () => context.pushNamed(Routes.memoryCreate),
                    ),
                  )
                else if (tab == MemoriesTab.grid)
                  const _GridTab()
                else
                  const _CalendarTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stat bar over the full-bleed photo grid.
class _GridTab extends ConsumerWidget {
  const _GridTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final photos = ref.watch(allPhotosProvider);
    final months = ref.watch(memoryMonthCountProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: LovyStatBar(
            items: [
              LovyStat(
                value: LovyFormat.count(photos.length),
                label: l10n.memoriesStatPhotos,
              ),
              LovyStat(
                value: LovyFormat.count(months),
                label: l10n.memoriesStatMonths,
              ),
            ],
          ),
        ),
        SizedBox(height: 14.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(LovyRadius.lg),
          child: LovyPhotoGrid(
            items: [
              for (final p in photos)
                LovyPhotoItem(id: '${p.memoryId}|${p.src}', src: p.src),
            ],
            onOpen: (item) => context.push(
              Routes.memoryDetailOf(item.id.split('|').first),
            ),
          ),
        ),
      ],
    );
  }
}

/// Every month holding a memory, newest first. Each day carrying a
/// memory is marked with an icon and opens that memory when tapped.
class _CalendarTab extends ConsumerWidget {
  const _CalendarTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final months = ref.watch(memoryMonthsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, entry) in months.indexed) ...[
          if (i > 0) SizedBox(height: 14.h),
          _MonthCard(month: entry.month, memories: entry.memories),
        ],
      ],
    );
  }
}

/// One month of the calendar tab.
class _MonthCard extends ConsumerWidget {
  const _MonthCard({required this.month, required this.memories});

  final DateTime month;

  /// Every memory falling in [month].
  final List<Memory> memories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final isCurrentMonth = month.year == now.year && month.month == now.month;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;

    // Memories keyed by day-of-month. A day can hold more than one.
    final byDay = <int, List<Memory>>{};
    for (final m in memories) {
      byDay.putIfAbsent(m.date.day, () => []).add(m);
    }

    // Blank cells push day 1 under its real weekday column. `weekday` is
    // 1..7 from Monday, so the row starts on Monday.
    final leading = DateTime(month.year, month.month).weekday - 1;

    final days = <LovyCalendarDay>[
      for (var i = 0; i < leading; i++) const LovyCalendarDay(),
      for (var d = 1; d <= daysInMonth; d++)
        if (isCurrentMonth && d == now.day && !byDay.containsKey(d))
          LovyCalendarDay(day: d, today: true)
        else if (byDay.containsKey(d))
          LovyCalendarDay(day: d, icon: Icons.favorite_rounded)
        else if (isCurrentMonth && d > now.day)
          const LovyCalendarDay()
        else
          LovyCalendarDay(day: d),
    ];

    return LovyCalendarCard(
      month: LovyFormat.monthYear(month, locale),
      days: days,
      onSelectDay: (day, _) {
        if (day.today) {
          context.pushNamed(Routes.memoryCreate);
          return;
        }
        final hits = day.day == null ? null : byDay[day.day];
        if (hits == null || hits.isEmpty) return;
        if (hits.length == 1) {
          context.push(Routes.memoryDetailOf(hits.first.id));
          return;
        }
        _MemoryPickerSheet.show(context, ref, hits);
      },
    );
  }
}

/// Lets the user pick which memory to open when a day holds several.
class _MemoryPickerSheet extends ConsumerWidget {
  const _MemoryPickerSheet({required this.memories});

  final List<Memory> memories;

  static void show(BuildContext context, WidgetRef ref, List<Memory> hits) {
    LovyBottomSheet.show<void>(
      context: context,
      builder: (_) => _MemoryPickerSheet(memories: hits),
      // Let the shell fade the floating tab bar out behind the sheet,
      // the same way every other sheet in the app does.
      onVisibilityChanged: (open) =>
          ref.read(sheetOpenProvider.notifier).state = open,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final couple = ref.watch(coupleProvider);
    final names = '${couple.you.name.split(' ').last} & '
        '${couple.partner.name.split(' ').last}';

    return LovyBottomSheet(
      title: l10n.memoriesDayPick,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, m) in memories.indexed) ...[
            if (i > 0) SizedBox(height: LovySpace.s2),
            _MemoryRow(
              memory: m,
              subtitle: l10n.memoriesPhotoBy(names, m.photoCount),
            ),
          ],
        ],
      ),
    );
  }
}

class _MemoryRow extends StatelessWidget {
  const _MemoryRow({required this.memory, required this.subtitle});

  final Memory memory;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return LovyCard(
      padded: true,
      onTap: () => context.push(Routes.memoryDetailOf(memory.id)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(LovyRadius.md),
            child: SizedBox(
              width: 56.w,
              height: 56.w,
              child: LovyImage(src: memory.cover, fit: BoxFit.cover),
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  memory.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LovyType.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LovyType.footnote.copyWith(color: c.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
