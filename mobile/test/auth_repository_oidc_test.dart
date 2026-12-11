import 'dart:convert';
import 'dart:typed_data';

import 'package:anchor/features/auth/data/remote/auth_service.dart';
import 'package:anchor/features/auth/data/repository/auth_repository.dart';
import 'package:anchor/features/auth/domain/auth_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Answer = (int status, Object body);

/// A server that answers each path from [routes]; a path it doesn't know
/// gets a 404, like an older server.
class _FakeServer implements HttpClientAdapter {
  _FakeServer(this.routes);

  final Map<String, _Answer> routes;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, body) =
        routes[options.path] ??
        (404, {'statusCode': 404, 'message': 'Not Found'});
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  Map<String, dynamic>? bodyOf(String path) =>
      requests.lastWhere((r) => r.path == path).data as Map<String, dynamic>?;

  @override
  void close({bool force = false}) {}
}

class _FakeAppAuth implements FlutterAppAuth {
  _FakeAppAuth({this.authorizeError});

  final Object? authorizeError;
  AuthorizationRequest? authorized;
  TokenRequest? redeemed;

  @override
  Future<AuthorizationResponse> authorize(AuthorizationRequest request) async {
    authorized = request;
    if (authorizeError case final error?) throw error;
    return const AuthorizationResponse(
      authorizationCode: 'app-code',
      codeVerifier: 'verifier',
      nonce: 'nonce-1',
      authorizationAdditionalParameters: {'iss': 'http://id.lan'},
    );
  }

  @override
  Future<TokenResponse> token(TokenRequest request) async {
    redeemed = request;
    return TokenResponse('idp-token', null, null, null, null, null, null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _session = {
  'access_token': 'access',
  'refresh_token': 'refresh',
  'user': {'id': 'u1', 'email': 'pat@example.com', 'name': 'Pat'},
};

const _config = {
  'enabled': true,
  'providerName': 'Pocket ID',
  'providers': [
    {
      'id': 'default',
      'name': 'Pocket ID',
      'issuerUrl': 'http://id.lan',
      'clientId': 'anchor',
    },
    {
      'id': 'work',
      'name': 'Work Keycloak',
      'issuerUrl': 'https://sso.example.org/realms/staff',
      'clientId': 'anchor-phone',
    },
  ],
};

const _endpoints = {
  'authorizationEndpoint': 'http://id.lan/auth',
  'tokenEndpoint': 'http://id.lan/token',
};

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  (AuthRepository, _FakeServer) repositoryWith(
    Map<String, _Answer> routes,
    FlutterAppAuth appAuth,
  ) {
    final server = _FakeServer({
      '/api/auth/oidc/config': (200, _config),
      ...routes,
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://anchor.test'))
      ..httpClientAdapter = server;
    return (
      AuthRepository(
        AuthService(dio),
        const FlutterSecureStorage(),
        appAuth: appAuth,
      ),
      server,
    );
  }

  test(
    "skips discovery and lets the server redeem the provider's code",
    () async {
      final appAuth = _FakeAppAuth();
      final (repository, server) = repositoryWith({
        '/api/auth/oidc/endpoints': (200, _endpoints),
        '/api/auth/oidc/exchange/mobile-code': (201, _session),
      }, appAuth);

      final user = await repository.loginWithOidc();

      expect(user?.email, 'pat@example.com');
      final request = appAuth.authorized!;
      expect(request.issuer, isNull);
      expect(
        request.serviceConfiguration?.authorizationEndpoint,
        'http://id.lan/auth',
      );
      expect(
        request.serviceConfiguration?.tokenEndpoint,
        'http://id.lan/token',
      );
      expect(request.allowInsecureConnections, isTrue);
      expect(server.bodyOf('/api/auth/oidc/exchange/mobile-code'), {
        'code': 'app-code',
        'code_verifier': 'verifier',
        'nonce': 'nonce-1',
        'iss': 'http://id.lan',
      });
      expect(appAuth.redeemed, isNull);
      expect(await repository.getToken(), 'access');
    },
  );

  test('names the provider it signs in with', () async {
    final appAuth = _FakeAppAuth();
    final (repository, server) = repositoryWith({
      '/api/auth/oidc/endpoints': (
        200,
        {
          'authorizationEndpoint': 'https://sso.example.org/auth',
          'tokenEndpoint': 'https://sso.example.org/token',
        },
      ),
      '/api/auth/oidc/exchange/mobile-code': (201, _session),
    }, appAuth);

    await repository.loginWithOidc(providerId: 'work');

    final endpoints = server.requests.firstWhere(
      (r) => r.path == '/api/auth/oidc/endpoints',
    );
    expect(endpoints.queryParameters, {'provider': 'work'});
    expect(appAuth.authorized?.clientId, 'anchor-phone');
    expect(appAuth.authorized?.allowInsecureConnections, isFalse);
    expect(
      server.bodyOf('/api/auth/oidc/exchange/mobile-code')?['provider'],
      'work',
    );
  });

  test('finishes the second step with the login code', () async {
    final appAuth = _FakeAppAuth();
    final (repository, server) = repositoryWith({
      '/api/auth/oidc/endpoints': (200, _endpoints),
      '/api/auth/oidc/exchange/mobile-code': (
        401,
        {
          'statusCode': 401,
          'code': 'TWO_STEP_REQUIRED',
          'message': 'Enter the code from your authenticator app',
          'loginCode': 'login-1',
        },
      ),
      '/api/auth/oidc/exchange': (201, _session),
    }, appAuth);

    final failure = await repository.loginWithOidc().then<Object?>(
      (_) => null,
      onError: (Object e) => e,
    );

    expect(failure, isA<TwoStepRequiredFailure>());
    final signIn = (failure as TwoStepRequiredFailure).providerSignIn!;
    expect(signIn.loginCode, 'login-1');
    expect(signIn.providerName, 'Pocket ID');

    final user = await repository.finishOidcSignIn(signIn, '123456');
    expect(user.id, 'u1');
    expect(server.bodyOf('/api/auth/oidc/exchange'), {
      'code': 'login-1',
      'totp': '123456',
    });
  });

  test("shows the provider's own error text from the server", () async {
    final (repository, _) = repositoryWith({
      '/api/auth/oidc/endpoints': (200, _endpoints),
      '/api/auth/oidc/exchange/mobile-code': (
        500,
        {
          'statusCode': 500,
          'code': 'OIDC_PROVIDER_ERROR',
          'message': 'OIDC provider error: Client authentication failed',
          'params': {'detail': 'Client authentication failed'},
        },
      ),
    }, _FakeAppAuth());

    await expectLater(
      repository.loginWithOidc(),
      throwsA(
        isA<ProviderSignInFailure>().having(
          (f) => f.detail,
          'detail',
          'Client authentication failed',
        ),
      ),
    );
  });

  test("shows the provider's error from its sign-in page", () async {
    final (repository, _) = repositoryWith(
      {'/api/auth/oidc/endpoints': (200, _endpoints)},
      _FakeAppAuth(
        authorizeError: FlutterAppAuthPlatformException(
          code: 'authorize_failed',
          platformErrorDetails: FlutterAppAuthPlatformErrorDetails(
            error: 'access_denied',
            errorDescription: 'Not allowed for this app',
          ),
        ),
      ),
    );

    await expectLater(
      repository.loginWithOidc(),
      throwsA(
        isA<ProviderSignInFailure>().having(
          (f) => f.detail,
          'detail',
          'Not allowed for this app',
        ),
      ),
    );
  });

  test(
    'falls back to discovery and the token exchange on older servers',
    () async {
      final appAuth = _FakeAppAuth();
      final (repository, server) = repositoryWith({
        '/api/auth/oidc/exchange/mobile': (201, _session),
      }, appAuth);

      final user = await repository.loginWithOidc();

      expect(user?.id, 'u1');
      expect(appAuth.authorized?.issuer, 'http://id.lan');
      expect(appAuth.authorized?.serviceConfiguration, isNull);
      expect(appAuth.authorized?.allowInsecureConnections, isTrue);
      expect(appAuth.redeemed?.codeVerifier, 'verifier');
      expect(appAuth.redeemed?.nonce, 'nonce-1');
      expect(server.bodyOf('/api/auth/oidc/exchange/mobile'), {
        'access_token': 'idp-token',
      });
    },
  );

  test('returns null when the person closes the sign-in page', () async {
    final (repository, _) = repositoryWith(
      {'/api/auth/oidc/endpoints': (200, _endpoints)},
      _FakeAppAuth(
        authorizeError: FlutterAppAuthUserCancelledException(
          code: 'authorize_failed',
          platformErrorDetails: FlutterAppAuthPlatformErrorDetails(),
        ),
      ),
    );

    expect(await repository.loginWithOidc(), isNull);
  });
}
