import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Renders a photo from a bundled asset, a file captured/picked on the
/// device (not uploaded yet), or a URL served by the Lovy API.
class LovyImage extends StatelessWidget {
  const LovyImage({
    super.key,
    required this.src,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallback,
  });

  final String src;
  final BoxFit fit;
  final double? width;
  final double? height;

  /// Shown while a remote photo loads and when any source fails.
  final Widget? fallback;

  static bool isRemote(String src) =>
      src.startsWith('http://') || src.startsWith('https://');

  static bool isAsset(String src) => src.startsWith('assets/');

  /// A local file the user picked that still has to be uploaded.
  static bool isLocalFile(String src) => !isRemote(src) && !isAsset(src);

  /// The API signs photo URLs, so the query string changes on every fetch
  /// while the object behind it does not: cache by the path alone.
  static String cacheKeyOf(String url) {
    final uri = Uri.tryParse(url);
    return uri == null ? url : uri.replace(query: '').toString();
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = fallback ??
        ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const SizedBox.expand(),
        );

    if (isRemote(src)) {
      return CachedNetworkImage(
        imageUrl: src,
        cacheKey: cacheKeyOf(src),
        fit: fit,
        width: width,
        height: height,
        fadeInDuration: const Duration(milliseconds: 150),
        placeholder: (_, __) => placeholder,
        errorWidget: (_, __, ___) => placeholder,
      );
    }
    if (isAsset(src)) {
      return Image.asset(
        src,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }
    return Image.file(
      File(src),
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}
