import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:anchor/app/app_bootstrap.dart';
import 'package:anchor/core/network/dio_provider.dart';
import 'package:anchor/core/network/saved_server.dart';
import 'package:anchor/core/network/server_addresses.dart';
import 'package:anchor/core/network/server_headers.dart';
import 'package:anchor/core/session/session_expired_provider.dart';
import 'package:anchor/core/storage/storage_keys.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeServer implements HttpClientAdapter {
  final asked = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked.add(options);
    return ResponseBody.fromString(
      jsonEncode({'app': 'anchor'}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _RealHttp extends HttpOverrides {}

/// A proxy that answers 401 without `X-Proxy-Key`, in front of a server
/// whose access token has run out.
Future<HttpServer> _proxiedServer(List<String> seen) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen((request) async {
    await request.drain<void>();
    final isAllowed = request.headers.value('X-Proxy-Key') == 'key-1';
    seen.add(
      '${request.method} ${request.uri.path} '
      '${isAllowed ? 'with' : 'without'} the header',
    );
    final response = request.response;
    if (!isAllowed) {
      response
        ..statusCode = HttpStatus.unauthorized
        ..headers.contentType = ContentType.html
        ..write('<h1>401 Unauthorized</h1>');
    } else if (request.uri.path == '/api/auth/refresh') {
      response
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'access_token': 'new-access',
            'refresh_token': 'new-refresh',
          }),
        );
    } else {
      final isFresh =
          request.headers.value('Authorization') == 'Bearer new-access';
      response
        ..statusCode = isFresh ? HttpStatus.ok : HttpStatus.unauthorized
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'message': isFresh ? 'ok' : 'Unauthorized'}));
    }
    await response.close();
  });
  return server;
}

void main() {
  group('parseServerHeaders', () {
    test('reads one Name: value per line, as a proxy shows them', () {
      final parsed = parseServerHeaders(
        'CF-Access-Client-Id: abc.access\n'
        'CF-Access-Client-Secret:  s3cr3t:with:colons  \n',
      );

      expect(parsed.errors, isEmpty);
      expect(parsed.headers, {
        'CF-Access-Client-Id': 'abc.access',
        'CF-Access-Client-Secret': 's3cr3t:with:colons',
      });
    });

    test('skips blank lines and # notes, and takes Windows line ends', () {
      final parsed = parseServerHeaders(
        '# from the tunnel page\r\n\r\nX-Token: 1\r\n   \r\n',
      );

      expect(parsed.errors, isEmpty);
      expect(parsed.headers, {'X-Token': '1'});
    });

    test('names each line that is wrong, counting from 1', () {
      final parsed = parseServerHeaders(
        'X-Good: yes\n'
        'no colon here\n'
        ': no name\n'
        'X-Empty:\n'
        'Bad Name: 1\n'
        'X-Emoji: ⚓\n'
        'Authorization: Bearer x\n'
        'x-anchor-protocol: 9\n'
        'x-good: again\n',
      );

      expect(parsed.headers, {'X-Good': 'yes'});
      expect(parsed.errors, [
        (line: 2, problem: ServerHeaderProblem.notNameValue),
        (line: 3, problem: ServerHeaderProblem.notNameValue),
        (line: 4, problem: ServerHeaderProblem.notNameValue),
        (line: 5, problem: ServerHeaderProblem.badName),
        (line: 6, problem: ServerHeaderProblem.badValue),
        (line: 7, problem: ServerHeaderProblem.reservedName),
        (line: 8, problem: ServerHeaderProblem.reservedName),
        (line: 9, problem: ServerHeaderProblem.repeatedName),
      ]);
    });

    test('nothing typed is no headers and no errors', () {
      final parsed = parseServerHeaders('');

      expect(parsed.headers, isEmpty);
      expect(parsed.errors, isEmpty);
    });
  });

  group('ServerHeaders', () {
    const saved = ServerHeaders(
      server: 'https://notes.example.com',
      text: 'X-Token: 1',
    );

    test('go only to the server they were saved for', () {
      expect(saved.forServer('https://notes.example.com'), {'X-Token': '1'});
      expect(saved.forServer('https://other.example.com'), isEmpty);
      expect(saved.forServer('http://notes.example.com'), isEmpty);
      expect(saved.forServer(null), isEmpty);
    });

    test('come back as saved', () {
      final read = ServerHeaders.fromJson(saved.toJson())!;

      expect(read.server, saved.server);
      expect(read.text, saved.text);
    });

    test('anything unreadable is as if none were saved', () {
      expect(ServerHeaders.fromJson(null), isNull);
      expect(ServerHeaders.fromJson('not json'), isNull);
      expect(ServerHeaders.fromJson('{"server": 1}'), isNull);
    });
  });

  test('every request carries them, besides the app’s own', () async {
    final server = _FakeServer();
    final dio = createServerDio(
      'https://notes.example.com',
      allowSelfSigned: false,
      headers: {'CF-Access-Client-Id': 'abc'},
    )..httpClientAdapter = server;

    await dio.get<Object?>('/api/notes');

    final sent = server.asked.single.headers;
    expect(sent['CF-Access-Client-Id'], 'abc');
    expect(sent['Accept'], 'application/json');
  });

  group('right after launch', () {
    test('the first request and its refresh carry them', () async {
      final seen = <String>[];
      final server = await _proxiedServer(seen);
      addTearDown(() => server.close(force: true));
      final url = 'http://127.0.0.1:${server.port}';
      FlutterSecureStorage.setMockInitialValues({
        StorageKeys.accessToken: 'old-access',
        StorageKeys.refreshToken: 'old-refresh',
      });
      final container = ProviderContainer(
        overrides: [
          appBootstrapProvider.overrideWithValue(
            AppBootstrap(
              server: SavedServer(
                url: url,
                addresses: ServerAddressList(primary: url),
                headers: ServerHeaders(server: url, text: 'X-Proxy-Key: key-1'),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final response = await HttpOverrides.runWithHttpOverrides(
        () => container.read(dioProvider).get<Object?>('/api/health'),
        _RealHttp(),
      );

      expect(response.statusCode, 200);
      expect(seen, [
        'GET /api/health with the header',
        'POST /api/auth/refresh with the header',
        'GET /api/health with the header',
      ]);
      expect(container.read(sessionExpiredProvider), isFalse);
    });

    test('the first request goes to the address in use, with them', () {
      const home = 'https://notes.home.example';
      const away = 'https://notes.example.com';
      FlutterSecureStorage.setMockInitialValues({});
      final container = ProviderContainer(
        overrides: [
          appBootstrapProvider.overrideWithValue(
            const AppBootstrap(
              server: SavedServer(
                url: home,
                addresses: ServerAddressList(
                  primary: home,
                  others: [away],
                  lastWorking: away,
                ),
                allowSelfSignedCert: true,
                headers: ServerHeaders(server: away, text: 'X-Proxy-Key: 1'),
              ),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final dio = container.read(dioProvider);

      expect(dio.options.baseUrl, away);
      expect(dio.options.headers['X-Proxy-Key'], '1');
      // Trusts the server's own certificate.
      expect(
        (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient,
        isNotNull,
      );
    });
  });

  group('serverHeaderProblemOf', () {
    test('a row left blank is no header and no problem', () {
      expect(serverHeaderProblemOf('', ''), isNull);
      expect(serverHeaderProblemOf('  ', ' '), isNull);
    });

    test('names what is wrong with one row', () {
      expect(serverHeaderProblemOf('', 'abc'), ServerHeaderProblem.missingName);
      expect(
        serverHeaderProblemOf('X-Token', ''),
        ServerHeaderProblem.missingValue,
      );
      expect(
        serverHeaderProblemOf('X Token', 'abc'),
        ServerHeaderProblem.badName,
      );
      expect(
        serverHeaderProblemOf('X-Token', 'caf\u{1F600}'),
        ServerHeaderProblem.badValue,
      );
      expect(
        serverHeaderProblemOf('authorization', 'Bearer x'),
        ServerHeaderProblem.reservedName,
      );
      expect(
        serverHeaderProblemOf('X-Anchor-Protocol', '9'),
        ServerHeaderProblem.reservedName,
      );
      expect(
        serverHeaderProblemOf('x-token', 'b', earlierNames: ['X-Token']),
        ServerHeaderProblem.repeatedName,
      );
      expect(serverHeaderProblemOf('X-Token', 'abc'), isNull);
    });
  });

  group('header rows', () {
    test('come from the saved lines, skipping blanks and # notes', () {
      expect(
        serverHeaderRowsOf(
          'CF-Access-Client-Id: abc\n\n# note\r\nX-Secret:  a:b  \nOdd',
        ),
        [
          (name: 'CF-Access-Client-Id', value: 'abc'),
          (name: 'X-Secret', value: 'a:b'),
          (name: 'Odd', value: ''),
        ],
      );
    });

    test('are saved one per line, leaving out blank rows', () {
      final text = serverHeaderTextOf([
        (name: ' CF-Access-Client-Id ', value: 'abc '),
        (name: '', value: ''),
        (name: 'X-Secret', value: 'a:b'),
      ]);

      expect(text, 'CF-Access-Client-Id: abc\nX-Secret: a:b');
      expect(parseServerHeaders(text).headers, {
        'CF-Access-Client-Id': 'abc',
        'X-Secret': 'a:b',
      });
    });
  });
}
