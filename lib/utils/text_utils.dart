/// Utilitas kecil untuk memproses konten HTML dari Filament.
library;

const Map<String, String> _entities = {
  '&nbsp;': ' ',
  '&amp;': '&',
  '&lt;': '<',
  '&gt;': '>',
  '&quot;': '"',
  '&#39;': "'",
  '&apos;': "'",
  '&mdash;': '—',
  '&ndash;': '–',
  '&hellip;': '…',
};

String decodeEntities(String input) {
  var result = input;
  _entities.forEach((entity, replacement) {
    result = result.replaceAll(entity, replacement);
  });
  return result;
}

/// Membuang tag HTML dan menyisakan teks polos (untuk excerpt/ringkasan).
String stripHtml(String? input) {
  if (input == null || input.isEmpty) return '';
  final withoutImages =
      input.replaceAll(RegExp(r'<img[^>]*>', caseSensitive: false), '');
  final withBreaks = withoutImages.replaceAll(
    RegExp(r'</(p|div|li|h[1-6]|tr)>|<br\s*/?>', caseSensitive: false),
    '\n',
  );
  final withoutTags =
      withBreaks.replaceAll(RegExp(r'<[^>]+>'), ' ');
  return decodeEntities(withoutTags)
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .replaceAll(RegExp(r'\n\s*\n+'), '\n')
      .trim();
}

String excerpt(String? html, {int maxLength = 140}) {
  final plain = stripHtml(html).replaceAll(RegExp(r'\s+'), ' ');
  if (plain.length <= maxLength) return plain;
  final cut = plain.substring(0, maxLength);
  final lastSpace = cut.lastIndexOf(' ');
  return '${cut.substring(0, lastSpace > 40 ? lastSpace : cut.length).trim()}…';
}

/// Estimasi waktu baca (±200 kata per menit), minimal 1 menit.
String readingTime(String? html) {
  final wordCount = stripHtml(html)
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .length;
  final minutes = (wordCount / 200).ceil();
  return '${minutes < 1 ? 1 : minutes} min read';
}

String formatDate(DateTime? date) {
  if (date == null) return '—';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
