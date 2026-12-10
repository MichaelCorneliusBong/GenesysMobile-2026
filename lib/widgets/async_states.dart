import 'package:flutter/material.dart';

import '../api/graphql_client.dart';
import 'empty_state_card.dart';

/// Pesan error koneksi/GraphQL dengan tombol coba lagi.
class ErrorStateCard extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;

  const ErrorStateCard({super.key, required this.error, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final message = error is GraphqlException
        ? (error as GraphqlException).message
        : 'Terjadi kesalahan saat memuat data.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF14141A),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF3A1A1E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.cloud_off_outlined,
                  color: Color(0xFFE52E3D), size: 18),
              SizedBox(width: 8),
              Text(
                'GAGAL MEMUAT DATA',
                style: TextStyle(
                  color: Color(0xFFE52E3D),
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
            style: const TextStyle(
              color: Color(0xFF9E9EA8),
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
                label: const Text('Coba lagi'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF2A2A35)),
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

/// Placeholder loading sederhana untuk area konten.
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
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFE52E3D),
              ),
            ),
            if (label != null) ...[
              const SizedBox(height: 12),
              Text(
                label!,
                style: const TextStyle(
                  color: Color(0xFF757582),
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
