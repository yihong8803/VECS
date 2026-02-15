import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:vecs/core/theme/app_colors.dart';

import 'app_image_platform_stub.dart'
    if (dart.library.io) 'app_image_platform.dart' as platform;

class AppImage extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;

  const AppImage({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }
    if (path.startsWith('data:image')) {
      try {
        final base64 = path.split(',').last;
        final bytes = base64Decode(base64);
        return Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _buildPlaceholder(),
        );
      } catch (_) {
        return _buildPlaceholder();
      }
    }
    return platform.AppImagePlatform(
      path: path,
      width: width,
      height: height,
      fit: fit,
      placeholder: _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Icon(
      Icons.image_not_supported,
      size: 48,
      color: AppColors.iconMuted,
    );
  }
}
