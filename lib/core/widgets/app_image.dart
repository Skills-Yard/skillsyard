import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Renders a local asset or, when [path] is an http(s) URL, a disk-cached
/// network image — with rounded corners and a graceful placeholder so a
/// missing/failed image never crashes a screen.
class AppImage extends StatelessWidget {
  const AppImage(
    this.path, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.cacheWidth,
  });

  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  /// Decode network images at most this many pixels wide (full size if null).
  final int? cacheWidth;

  bool get _isNetwork => path.startsWith('http://') || path.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final Widget image = path.isEmpty
        ? _placeholder()
        : _isNetwork
            ? CachedNetworkImage(
                imageUrl: path,
                memCacheWidth: cacheWidth,
                width: width,
                height: height,
                fit: fit,
                placeholder: (context, url) => _placeholder(),
                errorWidget: (context, url, error) => _placeholder(),
              )
            : Image.asset(
                path,
                width: width,
                height: height,
                fit: fit,
                errorBuilder: (context, error, stackTrace) => _placeholder(),
              );

    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: AppColors.surfaceMuted),
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.textMuted,
        size: 28,
      ),
    );
  }
}
