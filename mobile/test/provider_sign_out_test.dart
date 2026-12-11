import 'dart:convert';
import 'dart:typed_data';

import 'package:anchor/core/storage/storage_keys.dart';
import 'package:anchor/features/auth/data/remote/auth_service.dart';
import 'package:anchor/features/auth/data/repository/auth_repository.dart';
import 'package:anchor/features/auth/domain/provider_sign_out.dart';
import 'package:dio/dio.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with [reply] and keeps what was sent.
class _Server implements HttpClientAdapter {
  _Server(this.reply);

  final Object? reply;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(reply),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeAppAuth extends FlutterAppAuth {
  _FakeAppAuth({this.error});

  final Object? error;
  final endSessions = <EndSessionRequest>[];

  @override
  Future<EndSessionResponse> endSession(EndSessionRequest request) async {
    endSessions.add(request);
    final failure = error;
    if (failure != null) throw failure;
    return EndSessionResponse(null);
  }
}

const _signOut = {
  'url': 'https://id.example.com/logout?id_token_hint=t',
  'idTokenHint': 'the-id-token',
  'endSessionEndpoint': 'https://id.example.com/logout',
  'authorizationEndpoint': 'https://id.example.com/authorize',
  'tokenEndpoint': 'https://id.example.com/token',
};

AuthService _service(_Server server) => AuthService(
  Dio(BaseOptions(baseUrl: 'https://anchor.test'))..httpClientAdapter = server,
);

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      StorageKeys.accessToken: 'access',
      StorageKeys.refreshToken: 'refresh',
    });
  });

  test('signing out reads how to sign out of the provider too', () async {
    final signOut = await _service(
      _Server({'providerSignOut': _signOut}),
    ).revokeRefreshToken('refresh');
    expect(signOut?.idTokenHint, 'the-id-token');
    expect(signOut?.endSessionEndpoint, 'https://id.example.com/logout');
  });

  test(
    'a server that asks for nothing more, or an older one, gets nothing',
    () async {
      expect(
        await _service(_Server(<String, Object>{})).revokeRefreshToken('r'),
        isNull,
      );
      expect(await _service(_Server(null)).revokeRefreshToken('r'), isNull);
    },
  );

  test(
    'the phone sends the provider ID token along when it signs in',
    () async {
      final server = _Server({'access_token': 'a', 'refresh_token': 'r'});
      await _service(server).exchangeOidcMobileToken('t', idToken: 'id-1');
      await _service(server).exchangeOidcMobileToken('t');
      expect(server.requests[0].data, {
        'access_token': 't',
        'id_token': 'id-1',
      });
      expect(server.requests[1].data, {'access_token': 't'});
    },
  );

  test(
    'logout clears the session and hands back the provider sign-out',
    () async {
      const storage = FlutterSecureStorage();
      final repository = AuthRepository(
        _service(_Server({'providerSignOut': _signOut})),
        storage,
        appAuth: _FakeAppAuth(),
      );
      final signOut = await repository.logout();
      expect(signOut?.idTokenHint, 'the-id-token');
      expect(await storage.read(key: StorageKeys.refreshToken), isNull);
    },
  );

  test(
    'the provider page opens with the ID token and comes back to the app',
    () async {
      final appAuth = _FakeAppAuth();
      final repository = AuthRepository(
        _service(_Server(null)),
        const FlutterSecureStorage(),
        appAuth: appAuth,
      );
      await repository.endProviderSession(ProviderSignOut.fromJson(_signOut)!);
      final request = appAuth.endSessions.single;
      expect(request.idTokenHint, 'the-id-token');
      expect(request.postLogoutRedirectUrl, 'anchor://oidc/callback');
      expect(
        request.serviceConfiguration?.endSessionEndpoint,
        'https://id.example.com/logout',
      );
    },
  );

  test('a provider that fails or is closed early never throws', () async {
    for (final error in [
      Exception('provider down'),
      FlutterAppAuthUserCancelledException(
        code: 'user_cancelled',
        platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
      ),
    ]) {
      final repository = AuthRepository(
        _service(_Server(null)),
        const FlutterSecureStorage(),
        appAuth: _FakeAppAuth(error: error),
      );
      await repository.endProviderSession(ProviderSignOut.fromJson(_signOut)!);
    }
  });
}
