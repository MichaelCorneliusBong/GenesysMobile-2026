/// Konfigurasi endpoint backend GenesysMeta.
///
/// Default mengarah ke API produksi GenesysMeta. Untuk backend lokal
/// (Docker), override dengan `--dart-define=GRAPHQL_URL=http://10.0.2.2/graphql`
/// karena `10.0.2.2` adalah alias host mesin dari Android emulator.
class ApiConfig {
  const ApiConfig._();

  static const String graphqlUrl = String.fromEnvironment(
    'GRAPHQL_URL',
    defaultValue: 'https://genesys.genesysmeta.web.id/graphql',
  );

  /// Origin untuk file storage Laravel (`storage/app/public`).
  /// Kosong berarti diturunkan otomatis dari [graphqlUrl].
  static const String storageBaseUrl = String.fromEnvironment(
    'STORAGE_BASE_URL',
    defaultValue: '',
  );

  static Uri get graphqlUri => Uri.parse(graphqlUrl);

  static String get _origin {
    if (storageBaseUrl.isNotEmpty) {
      return storageBaseUrl.endsWith('/')
          ? storageBaseUrl.substring(0, storageBaseUrl.length - 1)
          : storageBaseUrl;
    }
    final uri = graphqlUri;
    return '${uri.scheme}://${uri.authority}';
  }

  /// Mengubah path relatif storage (`local_image`, `thumbnail`) menjadi URL
  /// absolut. Nilai yang sudah absolut atau null dikembalikan apa adanya.
  static String? resolveImage(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final value = path.trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    if (value.startsWith('/')) return '$_origin$value';
    return '$_origin/storage/$value';
  }
}
