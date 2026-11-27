import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Displays a story image from either an API URL or a bundled asset path.
class NewsImage extends StatelessWidget {
  final String source;
  final double height;
  final double? width;

  const NewsImage({
    super.key,
    required this.source,
    required this.height,
    this.width,
  });

  Widget _placeholder() => Container(
    height: height,
    width: width ?? double.infinity,
    color: AppColors.background,
    alignment: Alignment.center,
    child: const Icon(Icons.article_outlined, color: AppColors.muted, size: 38),
  );

  @override
  Widget build(BuildContext context) {
    if (source.trim().isEmpty) return _placeholder();
    final imageProvider = source.startsWith('http://') || source.startsWith('https://')
        ? NetworkImage(source) as ImageProvider
        : AssetImage(source);

    return Image(
      image: imageProvider,
      height: height,
      width: width ?? double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }
}
