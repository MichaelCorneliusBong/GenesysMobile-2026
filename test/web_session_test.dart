import 'package:flutter_test/flutter_test.dart';
import 'package:genesysmobile_2026/api/web_session.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('menyimpan cookie sesi dan mengikuti redirect setelah login', () async {
    final requests = <String>[];
    final client = MockClient((request) async {
      requests.add(
        '${request.method} ${request.url.path} '
        'cookie=${request.headers['Cookie'] ?? '-'}',
      );

      if (request.method == 'GET' && request.url.path == '/login') {
        return http.Response(
          '<form><input type="hidden" name="_token" value="tok123"></form>',
          200,
        );
      }

      if (request.method == 'POST' && request.url.path == '/login') {
        expect(request.bodyFields['_token'], 'tok123');
        expect(request.bodyFields['email'], 'duelist@example.com');
        return http.Response(
          '',
          302,
          headers: {
            'location': '/',
            'set-cookie': 'genesys_session=abc123; path=/; httponly',
          },
        );
      }

      return http.Response('home', 200);
    });

    final session = WebSession(
      client: client,
      baseUri: Uri.parse('https://genesys.test/'),
    );

    final loginPage = await session.get('/login');
    expect(loginPage.body, contains('_token'));

    final result = await session.postForm('/login', {
      '_token': 'tok123',
      'email': 'duelist@example.com',
      'password': 'secret123',
    });

    expect(result.url.path, '/');
    expect(result.statusCode, 200);
    expect(session.hasCookies, isTrue);
    expect(
      requests.any((entry) => entry.contains('GET / cookie=genesys_session=abc123')),
      isTrue,
    );
  });
}
