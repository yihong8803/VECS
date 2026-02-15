import 'dart:io' show File;

import 'package:flutter/material.dart';

import '../data/data_storage.dart';

class AppImagePlatform extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget placeholder;

  const AppImagePlatform({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    required this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    try {
      final fullPath = DataStorage.getFullPath(path);
      return Image.file(
        File(fullPath),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => placeholder,
      );
    } catch (_) {
      return placeholder;
    }
  }
}
