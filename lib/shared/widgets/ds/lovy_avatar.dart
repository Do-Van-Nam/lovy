import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/lovy_colors.dart';
import '../../../core/theme/lovy_tokens.dart';

/// `.lk-avatar--xs | --sm | --md | --lg | --xl`
enum LovyAvatarSize { xs, sm, md, lg, xl }

/// `.lk-avatar--ring` / `--ring-muted`
enum LovyAvatarRing { none, accent, muted }

/// Round avatar with initials fallback — port of the Locket `Avatar`.
class LovyAvatar extends StatelessWidget {
  const LovyAvatar({
    super.key,
    this.src,
    this.name,
    this.size = LovyAvatarSize.md,
    this.ring = LovyAvatarRing.none,
  });

  /// Asset path or file path of the image.
  final String? src;
  final String? name;
  final LovyAvatarSize size;
  final LovyAvatarRing ring;

  double get _side => switch (size) {
        // The design annotates `xs` at 36px (`hint-size="36px,36px"`).
        LovyAvatarSize.xs => 36,
        LovyAvatarSize.sm => 44,
        LovyAvatarSize.md => 56,
        LovyAvatarSize.lg => 96,
        LovyAvatarSize.xl => 148,
      };

  double get _fontSize => switch (size) {
        LovyAvatarSize.xs => 13,
        LovyAvatarSize.sm => 15,
        LovyAvatarSize.md => 17,
        LovyAvatarSize.lg => 24,
        LovyAvatarSize.xl => 28,
      };

  static String _initials(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    return name
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((p) => p.isEmpty ? '' : p[0].toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final side = _side.w;
    final ringWidth = switch (ring) {
      LovyAvatarRing.none => 0.0,
      LovyAvatarRing.accent => 4.w,
      LovyAvatarRing.muted => 3.w,
    };
    final ringColor = switch (ring) {
      LovyAvatarRing.none => Colors.transparent,
      LovyAvatarRing.accent => c.accent,
      LovyAvatarRing.muted => c.surface4,
    };
    final initials = Center(
      child: Text(
        _initials(name),
        style: TextStyle(
          fontFamily: LovyType.family,
          fontSize: _fontSize.sp,
          fontWeight: FontWeight.w600,
          color: c.textSecondary,
        ),
      ),
    );

    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        color: c.surface3,
        shape: BoxShape.circle,
        border: ring == LovyAvatarRing.none
            ? null
            : Border.all(color: ringColor, width: ringWidth),
      ),
      clipBehavior: Clip.antiAlias,
      child: _image(src, initials) ?? initials,
    );
  }

  /// Seed avatars are bundled assets; picked ones are files on the device.
  static Widget? _image(String? src, Widget fallback) {
    if (src == null || src.isEmpty) return null;
    Widget onError(BuildContext _, Object _, StackTrace? _) => fallback;
    return src.startsWith('assets/')
        ? Image.asset(src, fit: BoxFit.cover, errorBuilder: onError)
        : Image.file(File(src), fit: BoxFit.cover, errorBuilder: onError);
  }
}
