import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HeroBanner extends StatelessWidget {
  final VoidCallback? onBrowseDecksTap;
  final VoidCallback? onSearchCardsTap;

  const HeroBanner({
    super.key,
    this.onBrowseDecksTap,
    this.onSearchCardsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: context.colors.accentSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: context.colors.accentBorder,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: context.colors.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'YU-GI-OH! GENESYS DATABASE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: context.colors.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
            children: [
              TextSpan(
                text: 'Master the\n',
                style: TextStyle(color: context.colors.text),
              ),
              TextSpan(
                text: 'Genesys Format',
                style: TextStyle(
                  color: context.colors.accent,
                  shadows: Theme.of(context).brightness == Brightness.dark
                      ? [
                          const Shadow(
                            color: Color(0x66E52E3D),
                            blurRadius: 16,
                          ),
                        ]
                      : null,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        Text(
          'Explore competitive deck lists, discover detailed strategy guides, browse community articles, analyze tier lists, search thousands of cards, and challenge yourself with interactive format quizzes.',
          style: TextStyle(
            color: context.colors.textMuted,
            fontSize: 13,
            height: 1.45,
          ),
        ),

        const SizedBox(height: 20),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: onBrowseDecksTap ??
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Opening Browse Decks...'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colors.accent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.style_outlined, size: 20),
                SizedBox(width: 8),
                Text(
                  'Browse Decks',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: onSearchCardsTap ??
                () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Opening Search Cards...'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
            style: OutlinedButton.styleFrom(
              backgroundColor: context.colors.surfaceAlt,
              foregroundColor: context.colors.text,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search, size: 20, color: context.colors.textSoft),
                SizedBox(width: 8),
                Text(
                  'Search Cards',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: context.colors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
