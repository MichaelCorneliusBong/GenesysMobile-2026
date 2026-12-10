import 'package:flutter/material.dart';

/// Pill merah kecil yang dipakai sebagai label di atas judul halaman.
class SectionBadge extends StatelessWidget {
  final String label;
  final bool showDot;

  const SectionBadge({
    super.key,
    required this.label,
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF421016),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF8B1D28),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showDot) ...[
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFFE52E3D),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFE52E3D),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
