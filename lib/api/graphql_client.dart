import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Error GraphQL / jaringan yang membawa pesan siap tampil ke UI.
class GraphqlException implements Exception {
  final String message;
  final int? statusCode;

  const GraphqlException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Client GraphQL minimal (POST JSON) untuk endpoint Strawberry FastAPI.
///
/// API bersifat read-only, jadi hanya query yang didukung di sini.
class GraphqlClient {
  GraphqlClient({
    http.Client? httpClient,
    Uri? endpoint,
    this.timeout = const Duration(seconds: 25),
  })  : _http = httpClient ?? http.Client(),
        _endpoint = endpoint ?? ApiConfig.graphqlUri;

  final http.Client _http;
  final Uri _endpoint;
  final Duration timeout;

  Future<Map<String, dynamic>> query(
    String document, {
    Map<String, dynamic>? variables,
  }) async {
    http.Response response;
    try {
      response = await _http
          .post(
            _endpoint,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'query': document,
              if (variables != null && variables.isNotEmpty)
                'variables': variables,
            }),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw GraphqlException(
        'Koneksi ke server timeout. Periksa jaringan atau alamat API.',
      );
    } catch (_) {
      throw GraphqlException(
        'Tidak bisa menghubungi server (${_endpoint.origin}). '
        'Pastikan backend berjalan dan GRAPHQL_URL benar.',
      );
    }

    Map<String, dynamic>? body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>?;
    } catch (_) {
      body = null;
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw GraphqlException(
        'Server membalas HTTP ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }

    if (body == null) {
      throw GraphqlException('Respons server bukan JSON yang valid.');
    }

    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      final message = first is Map && first['message'] != null
          ? first['message'].toString()
          : 'GraphQL error tidak dikenal.';
      throw GraphqlException(message);
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const GraphqlException('Respons GraphQL tidak berisi data.');
    }
    return data;
  }
}
