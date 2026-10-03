import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

import '../../../../core/extensions/l10n_extension.dart';
import '../../../../core/theme/lovy_colors.dart';
import '../../../../core/theme/lovy_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/zodiac.dart';
import '../../../../data/models/partner.dart';
import '../../../../shared/widgets/ds/ds.dart';

/// The two-up profile card on the home screen, with the accent heart
/// beating between the pair.
class PartnerCard extends StatelessWidget {
  const PartnerCard({
    super.key,
    required this.you,
    required this.partner,
    required this.now,
    this.onTapPartner,
  });

  final Partner you;
  final Partner partner;
  final DateTime now;

  /// Opens the profile sheet for the tapped half of the couple.
  final ValueChanged<Partner>? onTapPartner;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 18.h),
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(LovyRadius.xl),
        border: Border.all(color: c.hairline),
        boxShadow: c.shadowFloat,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _PartnerColumn(
                  partner: you,
                  now: now,
                  onTap: onTapPartner == null ? null : () => onTapPartner!(you),
                ),
              ),
              SizedBox(width: LovySpace.s2),
              Expanded(
                child: _PartnerColumn(
                  partner: partner,
                  now: now,
                  onTap: onTapPartner == null
                      ? null
                      : () => onTapPartner!(partner),
                ),
              ),
            ],
          ),
          const _BeatingHeart(),
        ],
      ),
    );
  }
}

class _PartnerColumn extends StatelessWidget {
  const _PartnerColumn({required this.partner, required this.now, this.onTap});

  final Partner partner;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final l10n = context.l10n;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LovyAvatar(
            src: partner.avatar,
            name: partner.name,
            size: LovyAvatarSize.lg,
            ring: LovyAvatarRing.none,
          ),
          SizedBox(height: LovySpace.s2),
          Text(
            partner.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: LovyType.family,
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: c.textPrimary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '(${partner.nickname})',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: LovyType.family,
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              height: 1.2,
              color: c.accent,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            l10n.homeAgeLine(
              partner.ageOn(now),
              LovyFormat.date(partner.birthday),
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: LovyType.family,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: c.textSecondary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            Zodiac.of(partner.birthday).label(l10n),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: LovyType.family,
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: c.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

/// The looping heart animation sitting between the pair, on the same
/// accent disc the static heart used to sit on. Tapping it sends a
/// burst of hearts up over the whole screen.
class _BeatingHeart extends StatelessWidget {
  const _BeatingHeart();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return PressScale(
      onTap: () => _HeartBurst.show(context),
      child: Container(
        width: 34.w,
        height: 34.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.accent,
          shape: BoxShape.circle,
          boxShadow: c.glowAccent,
        ),
        // The source animation draws a pure-red heart, which muddies
        // against the pink disc — tint it to the on-accent foreground the
        // static icon used.
        child: Lottie.asset(
          'assets/lottie/love.json',
          width: 22.w,
          height: 22.w,
          fit: BoxFit.contain,
          repeat: true,
          delegates: LottieDelegates(
            values: [
              ValueDelegate.color(const ['**'], value: c.onAccent),
            ],
          ),
        ),
      ),
    );
  }
}

/// The tap feedback for the heart: a one-shot burst of hearts played
/// full-screen in an [Overlay], above everything including the tab bar.
///
/// The source animation is authored at phone size (390x844), so it is
/// stretched to cover the screen and left transparent — only the hearts
/// themselves paint. It ignores pointers so the screen stays usable while
/// it runs, and removes itself the moment it finishes.
class _HeartBurst extends StatefulWidget {
  const _HeartBurst({required this.onDone});

  final VoidCallback onDone;

  /// Inserts one burst into the overlay. Safe to call again while an
  /// earlier burst is still running — each one owns its own entry.
  static void show(BuildContext context) {
    final overlay = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _HeartBurst(onDone: () => entry.remove()),
    );
    overlay.insert(entry);
  }

  @override
  State<_HeartBurst> createState() => _HeartBurstState();
}

class _HeartBurstState extends State<_HeartBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  bool _done = false;

  /// Tears the overlay entry down once, after the current frame — removing
  /// it mid-build would fail.
  void _finish() {
    if (_done) return;
    _done = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Lottie.asset(
        'assets/lottie/hearts_feedback.json',
        controller: _controller,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        repeat: false,
        onLoaded: (composition) {
          _controller
            ..duration = composition.duration
            ..forward().whenCompleteOrCancel(_finish);
        },
      ),
    );
  }
}
