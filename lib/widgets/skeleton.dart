import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Animasi kilau yang dipakai semua skeleton.
class SkeletonShimmer extends StatefulWidget {
  final Widget child;

  const SkeletonShimmer({super.key, required this.child});

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final progress = _controller.value;

        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(-1.5 + 3 * progress, 0),
            end: Alignment(-0.5 + 3 * progress, 0),
            colors: [
              colors.surfaceAlt,
              colors.borderStrong,
              colors.surfaceAlt,
            ],
            stops: const [0.2, 0.5, 0.8],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

/// Satu balok abu-abu sebagai pengganti teks atau gambar.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: context.colors.surfaceAlt,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Skeleton berbentuk baris teks. Dipakai di dalam [SkeletonShimmer].
class SkeletonLines extends StatelessWidget {
  final int lines;
  final double lineHeight;
  final double spacing;
  final List<double>? widths;

  const SkeletonLines({
    super.key,
    this.lines = 3,
    this.lineHeight = 14,
    this.spacing = 10,
    this.widths,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < lines; i++) ...[
          if (i > 0) SizedBox(height: spacing),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: widths != null && i < widths!.length
                ? widths![i]
                : (i == lines - 1 ? 0.6 : 1.0),
            child: SkeletonBox(height: lineHeight),
          ),
        ],
      ],
    );
  }
}

/// Skeleton untuk daftar kartu dalam grid 2 kolom.
class SkeletonCardGrid extends StatelessWidget {
  final int itemCount;

  const SkeletonCardGrid({super.key, this.itemCount = 4});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.66,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) => DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.surfaceAlt,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }
}

/// Skeleton untuk daftar baris (deck, guide, article).
class SkeletonTileList extends StatelessWidget {
  final int itemCount;

  const SkeletonTileList({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: Column(
        children: [
          for (var i = 0; i < itemCount; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 64, height: 64, radius: 8),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SkeletonBox(height: 14),
                      const SizedBox(height: 10),
                      const SkeletonBox(height: 12, width: 120),
                      const SizedBox(height: 10),
                      const SkeletonBox(height: 12, width: 80),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
