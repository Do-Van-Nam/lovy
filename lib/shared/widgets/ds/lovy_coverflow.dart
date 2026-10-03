import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// The home-screen carousel: a fanned deck of cards. The centred card
/// sits flat, fully lit and on top; its neighbours slide outwards, tilt
/// away and tuck their inner edge back *under* it, so only a narrow
/// strip of each one shows past its edge — like a deck of cards being
/// flipped through.
///
/// For a signed offset `d` (card centres from the viewport centre, in
/// card widths, clamped to ±1.6) each card gets
/// `translateX(d*peekShift) translateZ(-|d|*220px) rotateY(d*28deg)
///  scale(1-|d|*0.12)`, plus — once past `|d| > 0.15`, so the centred
/// card stays solid — opacity `max(0.55, 1-|d|*0.3)` and a shade
/// falloff. `d > 0` (cards to the right) leans right
/// and `d < 0` (cards to the left) leans left, and the painting order is
/// reversed by distance so no neighbour ever covers the active card.
class LovyCoverflow extends StatefulWidget {
  const LovyCoverflow({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.cardWidth,
    required this.cardHeight,
    this.onPageChanged,
    this.controller,
  });

  final int itemCount;
  final Widget Function(BuildContext context, int index) itemBuilder;
  final double cardWidth;
  final double cardHeight;
  final ValueChanged<int>? onPageChanged;
  final PageController? controller;

  @override
  State<LovyCoverflow> createState() => _LovyCoverflowState();
}

class _LovyCoverflowState extends State<LovyCoverflow> {
  late final PageController _controller;

  /// How many cards either side of the active one are drawn. Only the
  /// immediate neighbours ever show a visible edge.
  static const int _sideCards = 1;

  /// How far a neighbour slides outwards per card-width of offset. At
  /// 0.7 the tilted, scaled-down neighbour still tucks its inner edge
  /// under the active card, leaving only a narrow strip showing past it.
  double get _peekShift => widget.cardWidth * 0.7;

  @override
  void initState() {
    super.initState();
    // The deck is drawn by hand, so the PageView underneath only supplies
    // paging: a full-width viewport makes one swipe advance one card.
    _controller = widget.controller ?? PageController(initialPage: 0);
  }

  @override
  void dispose() {
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  /// The controller's fractional page, falling back to the initial page
  /// until the viewport has been laid out (`page` is null before then).
  double get _page {
    if (_controller.hasClients && _controller.position.haveDimensions) {
      return _controller.page ?? _controller.initialPage.toDouble();
    }
    return _controller.initialPage.toDouble();
  }

  /// The transform for a card sitting `d` card-widths from the centre.
  ///
  /// Cards slide away from the centre and lean in the direction they
  /// sit: `d > 0` (to the right) rotates right, `d < 0` (to the left)
  /// rotates left. They still overlap the active card, so it is the
  /// painting order that keeps it in front — see `build`.
  Widget _card(Widget child, double d) {
    final a = d.abs();
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, 1 / 1100) // perspective: 1100px
        ..translate(d * _peekShift, 0.0, -a * 220)
        ..rotateY(d * 28 * math.pi / 180)
        ..scale(1 - a * 0.12),
      child: Opacity(
        // Full opacity while the card is (near) centred, so a neighbour's
        // translucent edge never washes the active card out.
        opacity: a < 0.15 ? 1.0 : (1 - a * 0.3).clamp(0.55, 1.0),
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(
            Colors.black.withValues(alpha: a > 0.15 ? a * 0.16 : 0),
            BlendMode.srcATop,
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.cardHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The painted deck. Far cards go down first and the active card
          // lands last, so nothing is ever drawn over it.
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final page = _page;
                final first = math.max(0, page.floor() - _sideCards);
                final last =
                    math.min(widget.itemCount - 1, page.ceil() + _sideCards);

                final visible = <int>[
                  for (var i = first; i <= last; i++) i,
                ]..sort((x, y) => (y - page).abs().compareTo((x - page).abs()));

                return Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    for (final index in visible)
                      _card(
                        SizedBox(
                          width: widget.cardWidth,
                          height: widget.cardHeight,
                          child: index == page.round()
                              ? widget.itemBuilder(context, index)
                              // A tap on a neighbour's peeking strip brings
                              // it to the centre instead of opening it.
                              : GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => _controller.animateToPage(
                                    index,
                                    duration: LovyMotion.slow,
                                    curve: LovyMotion.ease,
                                  ),
                                  child: IgnorePointer(
                                    child: widget.itemBuilder(context, index),
                                  ),
                                ),
                        ),
                        (index - page).clamp(-1.6, 1.6).toDouble(),
                      ),
                  ],
                );
              },
            ),
          ),

          // The scroll/paging mechanics. It sits on top so drags and page
          // snapping behave exactly like a PageView, but its pages are
          // transparent and hit-test-invisible, and the scrollable itself is
          // translucent (it defaults to opaque, which swallowed every tap),
          // so taps fall through to the card painted underneath while drags
          // still win the gesture arena here.
          Positioned.fill(
            child: PageView.builder(
              controller: _controller,
              hitTestBehavior: HitTestBehavior.translucent,
              itemCount: widget.itemCount,
              onPageChanged: widget.onPageChanged,
              itemBuilder: (context, index) => const IgnorePointer(
                child: SizedBox.expand(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `[data-cf-dots]` — the pill page indicator under the coverflow: the
/// active dot widens to 20px in the accent color.
class LovyDots extends StatelessWidget {
  const LovyDots({super.key, required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: LovyMotion.base,
            curve: LovyMotion.ease,
            margin: EdgeInsets.symmetric(horizontal: 3.w),
            width: (i == index ? 20 : 6).w,
            height: 6.h,
            decoration: BoxDecoration(
              color: i == index ? c.accent : c.surface4,
              borderRadius: BorderRadius.circular(LovyRadius.pill),
            ),
          ),
      ],
    );
  }
}
