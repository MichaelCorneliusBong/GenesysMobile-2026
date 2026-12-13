import 'package:flutter/material.dart';

import '../api/graphql_client.dart';
import 'empty_state_card.dart';
import '../theme/app_theme.dart';

class ErrorStateCard extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;

  const ErrorStateCard({super.key, required this.error, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final message = error is GraphqlException
        ? (error as GraphqlException).message
        : 'An error occurred while loading data.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.colors.dangerBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.cloud_off_outlined,
                  color: context.colors.accent, size: 18),
              SizedBox(width: 8),
              Text(
                'FAILED TO LOAD DATA',
                style: TextStyle(
                  color: context.colors.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: TextStyle(
              color: context.colors.textMuted,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 38,
              child: OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Try Again'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colors.text,
                  side: BorderSide(color: context.colors.borderStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class LoadingBlock extends StatelessWidget {
  final double height;
  final String? label;

  const LoadingBlock({super.key, this.height = 160, this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: context.colors.accent,
              ),
            ),
            if (label != null) ...[
              const SizedBox(height: 12),
              Text(
                label!,
                style: TextStyle(
                  color: context.colors.textMuted,
                  fontSize: 11,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyListState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const EmptyListState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyStateCard(
      icon: icon,
      title: title,
      description: description,
    );
  }
}
