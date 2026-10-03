import 'dart:io';

import 'package:flutter/material.dart';

/// Renders a photo from either a bundled asset or a file captured/picked
/// on the device, so the same widget serves seed data and user content.
class LovyImage extends StatelessWidget {
  const LovyImage({
    super.key,
    required this.src,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String src;
  final BoxFit fit;
  final double? width;
  final double? height;

  bool get _isAsset => src.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const SizedBox.expand(),
    );

    if (_isAsset) {
      return Image.asset(
        src,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) => fallback,
      );
    }
    return Image.file(
      File(src),
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}
