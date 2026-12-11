import 'dart:convert';
import 'dart:io';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/logging/log_tags.dart';
import '../../../../core/storage/secure_storage_provider.dart';
import '../../../../core/storage/storage_keys.dart';
import '../../domain/auth_failure.dart';
import '../../domain/device_session.dart';
import '../../domain/provider_sign_out.dart';
import '../../domain/user.dart';
import '../remote/auth_service.dart';

part 'auth_repository.g.dart';

/// The scheme must match `appAuthRedirectScheme` in
/// android/app/build.gradle.kts and the URL scheme in ios/Runner/Info.plist.
const _oidcRedirectUri = 'anchor://oidc/callback';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthRepository(authService, ref.watch(secureStorageProvider));
}

/// Failures are [AuthFailure]s.
class AuthRepository {
  final AuthService _authService;
  final FlutterSecureStorage _storage;
  final FlutterAppAuth _appAuth;

  AuthRepository(
    this._authService,
    this._storage, {
    FlutterAppAuth appAuth = const FlutterAppAuth(),
  }) : _appAuth = appAuth;

  Future<void> _saveUser(User user) async {
    final userJson = user.toJson();
    await _storage.write(
      key: StorageKeys.userData,
      value: jsonEncode(userJson),
    );
  }

  Future<User?> _loadUser() async {
    final userData = await _storage.read(key: StorageKeys.userData);
    if (userData != null) {
      try {
        final userJson = jsonDecode(userData) as Map<String, dynamic>;
        return User.fromJson(userJson);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Future<User> _saveSession(Map<String, dynamic> data) async {
    final user = User.fromJson(data['user'] as Map<String, dynamic>);
    await _storage.write(
      key: StorageKeys.accessToken,
      value: data['access_token'] as String,
    );
    await _storage.write(
      key: StorageKeys.refreshToken,
      value: data['refresh_token'] as String,
    );
    await _saveUser(user);
    return user;
  }

  Future<User> login(String email, String password, {String? code}) async {
    final data = await _authService.login(email, password, code: code);
    // Past the admin's deadline a password alone only sets up a passkey or
    // authenticator app, which happens on the web.
    final secondFactor = (data['user'] as Map<String, dynamic>)['secondFactor'];
    if (secondFactor is Map && secondFactor['blocked'] == true) {
      await _authService.revokeRefreshToken(data['refresh_token'] as String?);
      throw const SecondFactorSetupFailure();
    }
    return _saveSession(data);
  }

  /// Returns null when an admin has to approve the account first.
  Future<User?> register(String email, String password, String name) async {
    final data = await _authService.register(email, password, name);
    if (data['access_token'] == null) return null;
    return _saveSession(data);
  }

  Future<User> loginWithMagicCode(String code) async =>
      _saveSession(await _authService.redeemMagicLogin(code));

  /// Returns how to sign out of the provider too, when the server asks for
  /// it; see [endProviderSession].
  Future<ProviderSignOut?> logout() async {
    final refreshToken = await _storage.read(key: StorageKeys.refreshToken);
    final providerSignOut = await _authService.revokeRefreshToken(refreshToken);
    await _clearSession();
    return providerSignOut;
  }

  /// Signs out of the provider in its own browser page, which comes back to
  /// the app. Never throws: Anchor+ has signed out already.
  Future<void> endProviderSession(ProviderSignOut signOut) async {
    try {
      await _appAuth.endSession(
        EndSessionRequest(
          idTokenHint: signOut.idTokenHint,
          postLogoutRedirectUrl: _oidcRedirectUri,
          serviceConfiguration: AuthorizationServiceConfiguration(
            authorizationEndpoint: signOut.authorizationEndpoint,
            tokenEndpoint: signOut.tokenEndpoint,
            endSessionEndpoint: signOut.endSessionEndpoint,
          ),
          allowInsecureConnections:
              Uri.tryParse(signOut.endSessionEndpoint)?.scheme == 'http',
        ),
      );
    } on FlutterAppAuthUserCancelledException {
      // Closing the provider's page early leaves only the provider signed in.
    } catch (error) {
      AppLogger.instance.warn(
        LogTags.auth,
        'Provider sign-out failed',
        error: error,
      );
    }
  }

  /// Deletes the account on the server, then forgets it here.
  Future<void> deleteAccount(String? password) async {
    await _authService.deleteAccount(password);
    await _clearSession();
  }

  Future<void> _clearSession() async {
    await _storage.delete(key: StorageKeys.accessToken);
    await _storage.delete(key: StorageKeys.refreshToken);
    await _storage.delete(key: StorageKeys.userData);
  }

  Future<String?> getToken() {
    return _storage.read(key: StorageKeys.accessToken);
  }

  Future<User?> getCurrentUser() => _loadUser();

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    // Keeps this session; the server signs out every other one.
    final refreshToken = await _storage.read(key: StorageKeys.refreshToken);
    await _authService.changePassword(
      currentPassword,
      newPassword,
      refreshToken: refreshToken,
    );
  }

  /// The devices signed in as this person, this phone first.
  Future<List<DeviceSession>> listSessions() async {
    final refreshToken = await _storage.read(key: StorageKeys.refreshToken);
    final sessions = await _authService.listSessions(refreshToken);
    return sessions.map(DeviceSession.fromJson).toList();
  }

  Future<void> revokeSession(String id) => _authService.revokeSession(id);

  /// Signs out every other device; this one stays signed in.
  Future<void> logoutOtherDevices() async {
    final refreshToken = await _storage.read(key: StorageKeys.refreshToken);
    if (refreshToken == null || refreshToken.isEmpty) {
      throw StateError('No session to keep');
    }
    await _authService.logoutOthers(refreshToken);
  }

  /// Profile answers may leave out hasPassword; the stored value is kept then.
  Future<User> _profileFrom(Map<String, dynamic> data) async {
    final user = User.fromJson(data);
    if (data.containsKey('hasPassword')) return user;
    final stored = await _loadUser();
    return stored == null
        ? user
        : user.copyWith(hasPassword: stored.hasPassword);
  }

  Future<User> updateProfile({String? name}) async {
    final data = await _authService.updateProfile(name: name);
    final user = await _profileFrom(data);
    await _saveUser(user);
    return user;
  }

  Future<User> uploadProfileImage(File imageFile) async {
    final data = await _authService.uploadProfileImage(imageFile);
    final user = await _profileFrom(data);
    await _saveUser(user);
    return user;
  }

  Future<User> removeProfileImage() async {
    final data = await _authService.removeProfileImage();
    final user = await _profileFrom(data);
    await _saveUser(user);
    return user;
  }

  Future<User> getProfile() async {
    final data = await _authService.getProfile();
    final user = User.fromJson(data);
    await _saveUser(user);
    return user;
  }

  /// Signs in with one provider, the first when none is named. Returns null
  /// if the user cancelled.
  Future<User?> loginWithOidc({String? providerId}) async {
    final config = await _authService.getOidcConfig();
    final providers = config.signInProviders;
    final provider = providerId == null
        ? providers.firstOrNull
        : providers.where((p) => p.id == providerId).firstOrNull;
    final issuerUrl = provider?.issuerUrl?.trim();
    final clientId = provider?.clientId;
    if (provider == null ||
        issuerUrl == null ||
        issuerUrl.isEmpty ||
        clientId == null ||
        clientId.isEmpty) {
      throw const ProviderNotSetUpFailure();
    }

    final where = await _providerAddress(provider.id, issuerUrl);
    final AuthorizationResponse result;
    try {
      result = await _appAuth.authorize(
        AuthorizationRequest(
          clientId,
          _oidcRedirectUri,
          serviceConfiguration: where.configuration,
          issuer: where.issuer,
          scopes: ['openid', 'email', 'profile'],
          allowInsecureConnections: where.isInsecure,
        ),
      );
    } on FlutterAppAuthUserCancelledException {
      return null;
    } catch (error) {
      throw _providerFailure('Provider sign-in failed', error);
    }
    final code = result.authorizationCode;
    if (code == null || code.isEmpty) return null;
    final codeVerifier = result.codeVerifier;
    final iss = result.authorizationAdditionalParameters?['iss'];

    // The server redeems the code, so a client secret stays there.
    if (codeVerifier != null && codeVerifier.isNotEmpty) {
      final Map<String, dynamic>? session;
      try {
        session = await _authService.exchangeOidcMobileCode(
          code,
          codeVerifier,
          nonce: result.nonce,
          iss: iss is String ? iss : null,
          providerId: provider.id,
        );
      } on TwoStepRequiredFailure catch (failure) {
        final loginCode = failure.loginCode;
        if (loginCode == null) rethrow;
        throw TwoStepRequiredFailure(
          wasWrong: failure.wasWrong,
          providerSignIn: ProviderSignIn(
            loginCode: loginCode,
            providerId: provider.id,
            providerName: provider.name,
          ),
        );
      }
      if (session != null) return _saveSession(session);
    }

    // Older servers take the provider's access token instead.
    final TokenResponse token;
    try {
      token = await _appAuth.token(
        TokenRequest(
          clientId,
          _oidcRedirectUri,
          serviceConfiguration: where.configuration,
          issuer: where.issuer,
          authorizationCode: code,
          codeVerifier: codeVerifier,
          nonce: result.nonce,
          allowInsecureConnections: where.isInsecure,
        ),
      );
    } catch (error) {
      throw _providerFailure('Provider token exchange failed', error);
    }
    final idpAccessToken = token.accessToken;
    if (idpAccessToken == null || idpAccessToken.isEmpty) return null;

    return _exchangeOidc(
      ProviderSignIn(
        accessToken: idpAccessToken,
        providerId: provider.id,
        providerName: provider.name,
        idToken: token.idToken,
      ),
    );
  }

  /// The provider's endpoints from the server when it has them; otherwise
  /// AppAuth finds them from the issuer, as older servers expect.
  Future<_ProviderAddress> _providerAddress(
    String providerId,
    String issuerUrl,
  ) async {
    final endpoints = await _authService.getOidcEndpoints(
      providerId: providerId,
    );
    if (endpoints != null) {
      return _ProviderAddress(
        configuration: AuthorizationServiceConfiguration(
          authorizationEndpoint: endpoints.authorizationEndpoint,
          tokenEndpoint: endpoints.tokenEndpoint,
        ),
        isInsecure:
            _isHttp(endpoints.authorizationEndpoint) ||
            _isHttp(endpoints.tokenEndpoint),
      );
    }
    // AppAuth on Android crashes the app on an issuer it can't use, so only
    // a plain http(s) address reaches it, in Dart's normal form.
    final issuer = Uri.tryParse(issuerUrl);
    final scheme = issuer?.scheme;
    if (issuer == null ||
        issuer.host.isEmpty ||
        (scheme != 'http' && scheme != 'https')) {
      throw const ProviderSignInFailure();
    }
    return _ProviderAddress(
      issuer: issuer.toString(),
      isInsecure: scheme == 'http',
    );
  }

  static bool _isHttp(String url) => Uri.tryParse(url)?.scheme == 'http';

  AuthFailure _providerFailure(String message, Object error) {
    AppLogger.instance.warn(LogTags.auth, message, error: error);
    if (error is! FlutterAppAuthPlatformException) {
      return const ProviderSignInFailure();
    }
    final detail =
        (error.platformErrorDetails.errorDescription ?? error.message)?.trim();
    return ProviderSignInFailure(
      detail == null || detail.isEmpty ? null : detail,
    );
  }

  /// Finishes a provider sign-in that asked for the authenticator app's code.
  Future<User> finishOidcSignIn(ProviderSignIn signIn, String code) =>
      _exchangeOidc(signIn, code: code);

  /// Throws [TwoStepRequiredFailure] carrying [signIn] when the account wants
  /// the authenticator app's code, or the one sent was wrong.
  Future<User> _exchangeOidc(ProviderSignIn signIn, {String? code}) async {
    final Map<String, dynamic> session;
    try {
      final loginCode = signIn.loginCode;
      session = loginCode != null
          ? await _authService.exchangeOidcLoginCode(loginCode, totp: code)
          : await _authService.exchangeOidcMobileToken(
              signIn.accessToken!,
              providerId: signIn.providerId,
              totp: code,
              idToken: signIn.idToken,
            );
    } on TwoStepRequiredFailure catch (failure) {
      throw TwoStepRequiredFailure(
        wasWrong: failure.wasWrong,
        providerSignIn: signIn,
      );
    }
    return _saveSession(session);
  }
}

/// Where AppAuth finds the provider: [configuration], or discovery from
/// [issuer].
class _ProviderAddress {
  const _ProviderAddress({
    this.configuration,
    this.issuer,
    this.isInsecure = false,
  });

  final AuthorizationServiceConfiguration? configuration;
  final String? issuer;

  /// AppAuth refuses plain http unless told otherwise.
  final bool isInsecure;
}
