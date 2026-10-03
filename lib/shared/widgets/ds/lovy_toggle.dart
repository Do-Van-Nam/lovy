import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// `.lk-toggle` — 62×34 track with a 28px knob.
class LovyToggle extends StatelessWidget {
  const LovyToggle({
    super.key,
    required this.value,
    this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onChanged != null;

    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged!(!value) : null,
        child: AnimatedContainer(
          duration: LovyMotion.base,
          curve: LovyMotion.ease,
          width: 62.w,
          height: 34.h,
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: value ? c.accent : c.surface4,
            borderRadius: BorderRadius.circular(LovyRadius.pill),
          ),
          child: AnimatedAlign(
            duration: LovyMotion.base,
            curve: LovyMotion.ease,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                color: c.white,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x59000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
