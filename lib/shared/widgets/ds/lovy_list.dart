import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// `.lk-section` — a titled group of [LovyListRow]s on one rounded surface.
class LovyListSection extends StatelessWidget {
  const LovyListSection({
    super.key,
    required this.children,
    this.title,
    this.footnote,
    this.action,
  });

  final List<Widget> children;
  final String? title;
  final String? footnote;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null || action != null) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: LovySpace.s1),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title ?? '',
                  style: LovyType.title3.copyWith(color: c.textSecondary),
                ),
                if (action != null) action!,
              ],
            ),
          ),
          SizedBox(height: LovySpace.s3),
        ],
        Container(
          decoration: BoxDecoration(
            color: c.surface2,
            borderRadius: BorderRadius.circular(LovyRadius.lg),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(height: 1, thickness: 1, color: c.hairline),
                children[i],
              ],
            ],
          ),
        ),
        if (footnote != null) ...[
          SizedBox(height: LovySpace.s3),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: LovySpace.s1),
            child: Text(
              footnote!,
              style: LovyType.caption.copyWith(color: c.textTertiary),
            ),
          ),
        ],
      ],
    );
  }
}

/// `.lk-row` — one settings/detail row inside a [LovyListSection].
class LovyListRow extends StatelessWidget {
  const LovyListRow({
    super.key,
    required this.label,
    this.description,
    this.icon,
    this.trailing,
    this.trailingText,
    this.chevron = true,
    this.danger = false,
    this.onTap,
  });

  final String label;
  final String? description;
  final Widget? icon;

  /// Custom trailing widget; takes precedence over [trailingText].
  final Widget? trailing;
  final String? trailingText;

  /// Shows a chevron when no trailing content is supplied.
  final bool chevron;
  final bool danger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = danger ? c.danger : c.textPrimary;

    Widget? trail = trailing;
    trail ??= trailingText != null
        ? Text(
            trailingText!,
            style: LovyType.callout.copyWith(color: c.textTertiary),
          )
        : (chevron
            ? Icon(Icons.chevron_right_rounded, size: 20.sp, color: c.textTertiary)
            : null);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: c.accentDim,
        highlightColor: c.accentDim,
        child: Padding(
          padding: EdgeInsets.all(LovySpace.s4),
          child: Row(
            children: [
              if (icon != null) ...[
                SizedBox(
                  width: 26.w,
                  child: IconTheme.merge(
                    data: IconThemeData(color: fg, size: 20.sp),
                    child: icon!,
                  ),
                ),
                SizedBox(width: LovySpace.s4),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LovyType.callout.copyWith(color: fg),
                    ),
                    if (description != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        description!,
                        style:
                            LovyType.caption.copyWith(color: c.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              if (trail != null) ...[
                SizedBox(width: LovySpace.s4),
                trail,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
