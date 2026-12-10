import 'dart:convert';
import 'dart:typed_data';

import 'package:anchor/core/network/connectivity_provider.dart';
import 'package:anchor/core/network/server_config_provider.dart';
import 'package:anchor/core/theme/app_theme.dart';
import 'package:anchor/features/auth/data/remote/auth_service.dart';
import 'package:anchor/features/auth/domain/auth_failure.dart';
import 'package:anchor/features/auth/domain/oidc_config.dart';
import 'package:anchor/features/auth/domain/registration_mode.dart';
import 'package:anchor/features/auth/domain/user.dart';
import 'package:anchor/features/auth/presentation/auth_controller.dart';
import 'package:anchor/features/auth/presentation/login_screen.dart';
import 'package:anchor/features/auth/presentation/oidc_config_provider.dart';
import 'package:anchor/features/auth/presentation/registration_mode_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Recorder implements HttpClientAdapter {
  final bodies = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    bodies.add(options.data as Map<String, dynamic>);
    return ResponseBody.fromString(
      jsonEncode({'access_token': 'a', 'refresh_token': 'r'}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _signIn = ProviderSignIn(
  accessToken: 'idp-token',
  providerId: 'default',
  providerName: 'Pocket ID',
);

/// The provider signs in, then the server wants the authenticator's code:
/// the first one sent is wrong, the second right.
class _NeedsCode extends AuthController {
  final sent = <(ProviderSignIn, String)>[];

  @override
  Future<User?> build() async => null;

  @override
  Future<bool> loginWithOidc({String? providerId}) async =>
      throw const TwoStepRequiredFailure(providerSignIn: _signIn);

  @override
  Future<void> finishOidcSignIn(ProviderSignIn signIn, String code) async {
    sent.add((signIn, code));
    if (sent.length == 1) {
      throw TwoStepRequiredFailure(wasWrong: true, providerSignIn: signIn);
    }
  }
}

void main() {
  test(
    'the phone sends the authenticator code with the provider token',
    () async {
      final server = _Recorder();
      final service = AuthService(
        Dio(BaseOptions(baseUrl: 'https://anchor.test'))
          ..httpClientAdapter = server,
      );
      await service.exchangeOidcMobileToken('t1');
      await service.exchangeOidcMobileToken(
        't2',
        providerId: 'work',
        totp: '123456',
      );
      expect(server.bodies, [
        {'access_token': 't1'},
        {'access_token': 't2', 'provider': 'work', 'totp': '123456'},
      ]);
    },
  );

  testWidgets('a provider sign-in asks for the authenticator code', (
    tester,
  ) async {
    final auth = _NeedsCode();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWithValue(true),
          authControllerProvider.overrideWith(() => auth),
          serverUrlProvider.overrideWithValue('https://anchor.example.com'),
          oidcConfigProvider.overrideWith(
            (ref) async => const OidcConfig(
              enabled: true,
              providerName: 'Pocket ID',
              providers: [OidcProviderOption(id: 'default', name: 'Pocket ID')],
            ),
          ),
          registrationModeProvider.overrideWith(
            (ref) async => RegistrationMode.enabled,
          ),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: const LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue with Pocket ID'));
    await tester.pumpAndSettle();
    expect(find.text('One more step'), findsOneWidget);
    expect(
      find.text(
        'Pocket ID signed you in. Enter the code from your authenticator app to finish.',
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), '000000');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('That code isn’t right'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(auth.sent.map((s) => s.$2), ['000000', '123456']);
    expect(auth.sent.every((s) => s.$1.accessToken == 'idp-token'), isTrue);
  });
}
