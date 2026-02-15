import 'package:flutter/material.dart';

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
  Widget build(BuildContext context) => placeholder;
}
