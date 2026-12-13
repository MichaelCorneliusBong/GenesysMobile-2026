import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class GraphqlException implements Exception {
  final String message;
  final int? statusCode;

  const GraphqlException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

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
        'Server connection timed out. Check your network or API address.',
      );
    } catch (_) {
      throw GraphqlException(
        'Unable to reach server (${_endpoint.origin}). '
        'Ensure backend is running and GRAPHQL_URL is correct.',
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
        'Server responded with HTTP ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }

    if (body == null) {
      throw GraphqlException('Server response is not valid JSON.');
    }

    final errors = body['errors'];
    if (errors is List && errors.isNotEmpty) {
      final first = errors.first;
      final message = first is Map && first['message'] != null
          ? first['message'].toString()
          : 'Unknown GraphQL error.';
      throw GraphqlException(message);
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const GraphqlException('GraphQL response contains no data.');
    }
    return data;
  }
}
