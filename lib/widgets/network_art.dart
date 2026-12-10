import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Gambar jaringan dengan cache disk + placeholder konsisten.
///
/// `local_image`, `thumbnail`, dan `featured_card` bisa null di backend,
/// jadi widget ini selalu punya fallback "NO IMAGE".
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
      return _placeholder();
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      width: width,
      height: height,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (context, _) => _placeholder(loading: true),
      errorWidget: (context, _, _) => _placeholder(),
    );
  }

  Widget _placeholder({bool loading = false}) {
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
                child: const CircularProgressIndicator(
                  strokeWidth: 1.6,
                  color: Color(0xFF42424D),
                ),
              )
            else
              Icon(
                Icons.hide_image_outlined,
                color: const Color(0xFF42424D),
                size: iconSize,
              ),
            if (showLabel && !loading) ...[
              const SizedBox(height: 6),
              const Text(
                'NO IMAGE',
                style: TextStyle(
                  color: Color(0xFF42424D),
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
