class ApiConfig {
  const ApiConfig._();

  static const String graphqlUrl = String.fromEnvironment(
    'GRAPHQL_URL',
    defaultValue: 'https://genesys.genesysmeta.web.id/graphql',
  );

  static const String storageBaseUrl = String.fromEnvironment(
    'STORAGE_BASE_URL',
    defaultValue: '',
  );

  static Uri get graphqlUri => Uri.parse(graphqlUrl);

  static Uri get webUri =>
      Uri.parse('${graphqlUri.scheme}://${graphqlUri.authority}/');

  static String get _origin {
    if (storageBaseUrl.isNotEmpty) {
      return storageBaseUrl.endsWith('/')
          ? storageBaseUrl.substring(0, storageBaseUrl.length - 1)
          : storageBaseUrl;
    }
    final uri = graphqlUri;
    return '${uri.scheme}://${uri.authority}';
  }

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
