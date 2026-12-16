import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/extensions/l10n_extension.dart';
import '../../../core/network/error_messages.dart';
import '../../../shared/widgets/lovy_toast.dart';
import '../../../core/language/generated/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/ds/ds.dart';
import '../../../shared/widgets/lovy_image.dart';
import '../../memories/providers/memories_provider.dart';
import '../../shell/providers/couple_provider.dart';

/// "Chi tiết kỷ niệm" — cover, title, note, the pair, the photo gallery
/// and the share/delete actions.
class MemoryDetailScreen extends ConsumerWidget {
  const MemoryDetailScreen({super.key, required this.id});

  final String id;

  /// The screen's top bar: back, the centred title, and the edit action
  /// once the memory has actually loaded.
  PreferredSizeWidget _appBar(
    BuildContext context,
    L l10n,
    LovyColors c, {
    VoidCallback? onEdit,
  }) {
    return AppBar(
      backgroundColor: c.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      titleSpacing: 0,
      leadingWidth: LovySpace.bodyH + 40.w,
      leading: Padding(
        padding: EdgeInsets.only(left: LovySpace.bodyH),
        child: LovyIconButton(
          icon: const Icon(Icons.chevron_left_rounded),
          size: LovyIconButtonSize.sm,
          tooltip: l10n.commonBack,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(Routes.memories),
        ),
      ),
      title: Text(
        l10n.memoryDetailTitle,
        style: TextStyle(
          fontFamily: LovyType.family,
          fontSize: 18.sp,
          fontWeight: FontWeight.w800,
          color: c.textPrimary,
        ),
      ),
      actions: [
        if (onEdit != null)
          Padding(
            padding: EdgeInsets.only(right: LovySpace.bodyH),
            child: LovyIconButton(
              icon: FaIcon(FontAwesomeIcons.pen, size: 16.sp),
              size: LovyIconButtonSize.sm,
              variant: LovyIconButtonVariant.accent,
              tooltip: l10n.commonEdit,
              onPressed: onEdit,
            ),
          ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final c = context.c;
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LovyRadius.xl),
        ),
        title: Text(
          l10n.memoryDeleteConfirm,
          style: LovyType.title3.copyWith(color: c.textPrimary),
        ),
        content: Text(
          l10n.memoryDeleteConfirmDesc,
          style: LovyType.footnote.copyWith(color: c.textSecondary),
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
            child: Text(l10n.commonDelete, style: TextStyle(color: c.danger)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await ref.read(memoriesProvider.notifier).remove(id);
    } catch (e) {
      if (context.mounted) {
        showLovyToast(context, errorMessage(context.l10n, e), error: true);
      }
      return;
    }
    if (context.mounted) context.go(Routes.memories);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final l10n = context.l10n;
    final memory = ref.watch(memoryByIdProvider(id));
    final couple = ref.watch(coupleProvider);

    if (memory == null) {
      return Scaffold(
        backgroundColor: c.bg,
        appBar: _appBar(context, l10n, c),
        body: SafeArea(
          child: Center(
            child: LovyEmptyState(
              icon: Icons.photo_library_outlined,
              title: l10n.memoriesEmptyTitle,
            ),
          ),
        ),
      );
    }

    final names =
        '${couple.you.name.split(' ').last} & '
        '${couple.partner.name.split(' ').last}';

    return Scaffold(
      backgroundColor: c.bg,
      appBar: _appBar(
        context,
        l10n,
        c,
        onEdit: () => context.push(Routes.memoryEditOf(memory.id)),
      ),
      body: SafeArea(
        // The bottom inset rides in the list's own padding instead, so the
        // content scrolls through the gesture area rather than being
        // clipped above it.
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            LovySpace.bodyH,
            LovySpace.s2,
            LovySpace.bodyH,
            LovySpace.s8 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          children: [
            SizedBox(
              height: 236.h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(LovyRadius.xl),
                    child: LovyImage(src: memory.cover, fit: BoxFit.cover),
                  ),
                  Positioned(
                    left: 14.w,
                    top: 14.h,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 7.h,
                      ),
                      decoration: BoxDecoration(
                        color: c.scrim,
                        borderRadius: BorderRadius.circular(LovyRadius.pill),
                      ),
                      child: Text(
                        LovyFormat.date(memory.date),
                        style: TextStyle(
                          fontFamily: LovyType.family,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFFFFFFF),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: LovySpace.s4),

            Text(
              memory.title,
              style: TextStyle(
                fontFamily: LovyType.family,
                fontSize: 24.sp,
                fontWeight: FontWeight.w800,
                height: 1.2,
                color: c.textPrimary,
              ),
            ),
            if (memory.note.isNotEmpty) ...[
              SizedBox(height: 6.h),
              Text(
                memory.note,
                style: TextStyle(
                  fontFamily: LovyType.family,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                  color: c.textSecondary,
                ),
              ),
            ],
            SizedBox(height: 14.h),

            Row(
              children: [
                LovyAvatar(
                  src: couple.you.avatar,
                  name: couple.you.name,
                  size: LovyAvatarSize.xs,
                  ring: LovyAvatarRing.none,
                ),
                SizedBox(width: LovySpace.s2),
                LovyAvatar(
                  src: couple.partner.avatar,
                  name: couple.partner.name,
                  size: LovyAvatarSize.xs,
                  ring: LovyAvatarRing.none,
                ),
                SizedBox(width: LovySpace.s2),
                Expanded(
                  child: Text(
                    l10n.memoriesPhotoBy(names, memory.photoCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LovyType.footnote.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: memory.photos.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: LovySpace.s2,
                crossAxisSpacing: LovySpace.s2,
              ),
              itemBuilder: (context, i) => ClipRRect(
                borderRadius: BorderRadius.circular(LovyRadius.md),
                child: LovyImage(src: memory.photos[i], fit: BoxFit.cover),
              ),
            ),
            SizedBox(height: 14.h),

            Row(
              children: [
                LovyButton(
                  label: l10n.commonShare,
                  variant: LovyButtonVariant.secondary,
                  startIcon: FaIcon(FontAwesomeIcons.shareNodes, size: 15.sp),
                  onPressed: () => Share.share(
                    '${memory.title} · ${LovyFormat.date(memory.date)}',
                  ),
                ),
                SizedBox(width: LovySpace.s3),
                LovyButton(
                  label: l10n.memoryDelete,
                  variant: LovyButtonVariant.danger,
                  startIcon: FaIcon(
                    FontAwesomeIcons.solidTrashCan,
                    size: 15.sp,
                  ),
                  onPressed: () => _confirmDelete(context, ref),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
