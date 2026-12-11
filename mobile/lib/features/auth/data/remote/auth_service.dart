import 'dart:io';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/api_error.dart';
import '../../../../core/network/dio_provider.dart';
import '../../domain/auth_failure.dart';
import '../../domain/oidc_config.dart';
import '../../domain/oidc_endpoints.dart';
import '../../domain/provider_sign_out.dart';

part 'auth_service.g.dart';

@Riverpod(keepAlive: true)
AuthService authService(Ref ref) {
  final dio = ref.watch(dioProvider);
  return AuthService(dio);
}

/// A request that fails throws an [AuthFailure].
class AuthService {
  final Dio _dio;

  AuthService(this._dio);

  /// [code] is from the authenticator app, or a recovery code, once the
  /// account has two-step sign-in on.
  Future<Map<String, dynamic>> login(
    String email,
    String password, {
    String? code,
  }) => _send(
    () => _dio.post(
      '/api/auth/login',
      data: {'email': email, 'password': password, 'code': ?code},
    ),
  );

  /// The answer has tokens, or only the user while an admin still has to
  /// approve the account.
  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String name,
  ) => _send(
    () => _dio.post(
      '/api/auth/register',
      data: {'email': email, 'password': password, 'name': name},
    ),
  );

  /// Deletes the signed-in account, with everything in it.
  Future<void> deleteAccount(String? password) async {
    await _send<Object?>(
      () =>
          _dio.post('/api/auth/delete-account', data: {'password': ?password}),
    );
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword, {
    String? refreshToken,
  }) async {
    await _send<Object?>(
      () => _dio.post(
        '/api/auth/change-password',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
          'refreshToken': ?refreshToken,
        },
      ),
    );
  }

  /// The devices signed in, the one holding [refreshToken] marked.
  Future<List<Map<String, dynamic>>> listSessions(String? refreshToken) async {
    final response = await _send<List<dynamic>>(
      () => _dio.post(
        '/api/auth/sessions',
        data: {'refreshToken': ?refreshToken},
      ),
    );
    return response.cast<Map<String, dynamic>>();
  }

  Future<void> revokeSession(String id) async {
    await _send<Object?>(
      () => _dio.delete('/api/auth/sessions/${Uri.encodeComponent(id)}'),
    );
  }

  /// Signs out every session but [refreshToken]'s.
  Future<void> logoutOthers(String refreshToken) async {
    await _send<Object?>(
      () => _dio.post(
        '/api/auth/logout-others',
        data: {'refreshToken': refreshToken},
      ),
    );
  }

  Future<Map<String, dynamic>> updateProfile({String? name}) =>
      _send(() => _dio.patch('/api/auth/profile', data: {'name': ?name}));

  Future<Map<String, dynamic>> uploadProfileImage(File imageFile) =>
      _send(() async {
        final formData = FormData.fromMap({
          'image': await MultipartFile.fromFile(
            imageFile.path,
            filename: imageFile.path.split('/').last,
          ),
        });
        return _dio.post('/api/auth/profile/image', data: formData);
      });

  Future<Map<String, dynamic>> removeProfileImage() =>
      _send(() => _dio.delete('/api/auth/profile/image'));

  Future<Map<String, dynamic>> getProfile() =>
      _send(() => _dio.get('/api/auth/me'));

  Future<OidcConfig> getOidcConfig() async {
    try {
      final response = await _dio.get('/api/auth/oidc/config');
      return OidcConfig.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (error) {
      // Older servers have no OIDC endpoint.
      if (error.response?.statusCode == 404) return const OidcConfig();
      throw authFailureOf(error);
    }
  }

  Future<String?> getRegistrationMode() async {
    try {
      final response = await _dio.get('/api/auth/registration-mode');
      final data = response.data as Map<String, dynamic>;
      return data['mode'] as String?;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw authFailureOf(error);
    }
  }

  /// Null unless the server asks the app to sign out of the provider too.
  Future<ProviderSignOut?> revokeRefreshToken(String? refreshToken) async {
    if (refreshToken == null || refreshToken.isEmpty) return null;
    try {
      final response = await _dio.post(
        '/api/auth/logout',
        data: {'refreshToken': refreshToken},
      );
      final data = response.data;
      return ProviderSignOut.fromJson(
        data is Map ? data['providerSignOut'] : null,
      );
    } on Exception {
      // Local sign-out goes ahead anyway.
      return null;
    }
  }

  /// The first provider goes without its ID, so older servers take it too.
  /// [totp] is the authenticator app's code (or a recovery code), for an
  /// account that has one. [idToken] is the provider's ID token, which the
  /// server keeps for signing out of the provider too.
  Future<Map<String, dynamic>> exchangeOidcMobileToken(
    String accessToken, {
    String providerId = firstOidcProviderId,
    String? totp,
    String? idToken,
  }) => _send(
    () => _dio.post(
      '/api/auth/oidc/exchange/mobile',
      data: {
        'access_token': accessToken,
        if (providerId != firstOidcProviderId) 'provider': providerId,
        if (totp != null && totp.isNotEmpty) 'totp': totp,
        if (idToken != null && idToken.isNotEmpty) 'id_token': idToken,
      },
    ),
  );

  /// The provider's authorization and token endpoints, as the server found
  /// them. Null when the server predates them.
  Future<OidcEndpoints?> getOidcEndpoints({
    String providerId = firstOidcProviderId,
  }) async {
    try {
      final response = await _dio.get(
        '/api/auth/oidc/endpoints',
        queryParameters: {
          if (providerId != firstOidcProviderId) 'provider': providerId,
        },
      );
      final endpoints = OidcEndpoints.fromJson(response.data);
      // Not an Anchor+ server answering: a proxy or a captive portal.
      if (endpoints == null) throw const ProviderSignInFailure();
      return endpoints;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw authFailureOf(error);
    }
  }

  /// The server redeems the provider's authorization [code] with its own
  /// client credentials, so providers that need a client secret work too.
  /// [nonce] is the one AppAuth sent and [iss] the provider's issuer on the
  /// redirect, when it sends one. Null when the server predates this.
  Future<Map<String, dynamic>?> exchangeOidcMobileCode(
    String code,
    String codeVerifier, {
    String? nonce,
    String? iss,
    String providerId = firstOidcProviderId,
  }) async {
    final trimmedNonce = nonce?.trim();
    final trimmedIss = iss?.trim();
    try {
      final response = await _dio.post(
        '/api/auth/oidc/exchange/mobile-code',
        data: {
          'code': code,
          'code_verifier': codeVerifier,
          if (trimmedNonce != null && trimmedNonce.isNotEmpty)
            'nonce': trimmedNonce,
          if (trimmedIss != null && trimmedIss.isNotEmpty) 'iss': trimmedIss,
          if (providerId != firstOidcProviderId) 'provider': providerId,
        },
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) throw const ProviderSignInFailure();
      return data;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw authFailureOf(error);
    }
  }

  /// Finishes a provider sign-in with the server's one-time [loginCode] and
  /// the authenticator app's code.
  Future<Map<String, dynamic>> exchangeOidcLoginCode(
    String loginCode, {
    String? totp,
  }) => _send(
    () => _dio.post(
      '/api/auth/oidc/exchange',
      data: {
        'code': loginCode,
        if (totp != null && totp.isNotEmpty) 'totp': totp,
      },
    ),
  );

  /// Settings' magic login on the web: a one-time code for this phone.
  Future<Map<String, dynamic>> redeemMagicLogin(String code) => _send(
    () => _dio.post('/api/auth/magic-login/redeem', data: {'code': code}),
  );

  Future<T> _send<T>(Future<Response<dynamic>> Function() request) async {
    try {
      final response = await request();
      return response.data as T;
    } on DioException catch (error) {
      throw authFailureOf(error);
    }
  }
}

AuthFailure authFailureOf(DioException exception) {
  final apiError = exception.apiError;
  if (apiError is OfflineApiError ||
      apiError is TimeoutApiError ||
      apiError is CertificateApiError ||
      apiError is CancelledApiError) {
    return const UnreachableFailure();
  }
  final data = exception.response?.data;
  final body = data is Map ? data : const <Object?, Object?>{};
  final code = body['code'];
  final params = body['params'];
  final fields = body['fields'];
  final failure = AuthFailure.fromResponse(
    exception.response?.statusCode,
    body['message'],
    error: apiError,
    code: code is String ? code : null,
    params: params is Map ? params.cast<String, Object?>() : const {},
    fields: [
      if (fields is List)
        for (final entry in fields)
          if (entry is Map && entry['field'] is String)
            entry['field'] as String,
    ],
  );
  final loginCode = body['loginCode'];
  if (failure is TwoStepRequiredFailure &&
      loginCode is String &&
      loginCode.isNotEmpty) {
    return TwoStepRequiredFailure(
      wasWrong: failure.wasWrong,
      loginCode: loginCode,
    );
  }
  return failure;
}
