import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NetworkArt extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  final double iconSize;
  final bool showLabel;
  final double? width;
  final double? height;

  const NetworkArt({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.iconSize = 28,
    this.showLabel = true,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    if (imageUrl == null || imageUrl.isEmpty) {
      return _placeholder(context);
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      width: width,
      height: height,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (context, _) => _placeholder(context, loading: true),
      errorWidget: (context, _, _) => _placeholder(context),
    );
  }

  Widget _placeholder(BuildContext context, {bool loading = false}) {
    return SizedBox(
      width: width,
      height: height,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              SizedBox(
                width: iconSize * 0.6,
                height: iconSize * 0.6,
                child: CircularProgressIndicator(
                  strokeWidth: 1.6,
                  color: context.colors.textFaint,
                ),
              )
            else
              Icon(
                Icons.hide_image_outlined,
                color: context.colors.textFaint,
                size: iconSize,
              ),
            if (showLabel && !loading) ...[
              const SizedBox(height: 6),
              Text(
                'NO IMAGE',
                style: TextStyle(
                  color: context.colors.textFaint,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
