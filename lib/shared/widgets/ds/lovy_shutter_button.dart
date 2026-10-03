import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// `.lk-shutter--md | --lg`
enum LovyShutterSize { md, lg }

/// `.lk-shutter` — camera capture button: accent ring, white core,
/// and a rounded red square while recording.
class LovyShutterButton extends StatefulWidget {
  const LovyShutterButton({
    super.key,
    this.onPressed,
    this.size = LovyShutterSize.lg,
    this.recording = false,
  });

  final VoidCallback? onPressed;
  final LovyShutterSize size;
  final bool recording;

  @override
  State<LovyShutterButton> createState() => _LovyShutterButtonState();
}

class _LovyShutterButtonState extends State<LovyShutterButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // The design annotates the camera shutter at 88px (`hint-size`),
    // which is the stylesheet's `md` ring with an `lg` label.
    final ring = (widget.size == LovyShutterSize.lg ? 88.0 : 72.0).w;
    final core = (widget.size == LovyShutterSize.lg ? 68.0 : 56.0).w;
    final enabled = widget.onPressed != null;

    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        child: Container(
          width: ring,
          height: ring,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: c.accent, width: 5.w),
          ),
          child: AnimatedScale(
            scale: _down ? 0.9 : 1,
            duration: LovyMotion.fast,
            curve: LovyMotion.ease,
            child: AnimatedContainer(
              duration: LovyMotion.base,
              curve: LovyMotion.ease,
              width: core,
              height: core,
              decoration: BoxDecoration(
                color: widget.recording ? c.danger : c.white,
                borderRadius: BorderRadius.circular(
                  widget.recording ? LovyRadius.md : core,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
