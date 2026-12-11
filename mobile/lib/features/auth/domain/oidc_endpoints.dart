/// A provider's endpoints, as the server found them, so the app needs no
/// discovery of its own.
class OidcEndpoints {
  const OidcEndpoints({
    required this.authorizationEndpoint,
    required this.tokenEndpoint,
  });

  final String authorizationEndpoint;
  final String tokenEndpoint;

  /// Null unless both are there.
  static OidcEndpoints? fromJson(Object? json) {
    if (json is! Map) return null;
    final authorization = json['authorizationEndpoint'];
    final token = json['tokenEndpoint'];
    if (authorization is! String ||
        authorization.isEmpty ||
        token is! String ||
        token.isEmpty) {
      return null;
    }
    return OidcEndpoints(
      authorizationEndpoint: authorization,
      tokenEndpoint: token,
    );
  }
}
