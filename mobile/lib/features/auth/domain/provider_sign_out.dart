/// What the app needs to sign out of the provider too, after signing out of
/// Anchor+: the server says so when the session began with a provider that
/// signs out together with Anchor+.
class ProviderSignOut {
  const ProviderSignOut({
    required this.idTokenHint,
    required this.endSessionEndpoint,
    required this.authorizationEndpoint,
    required this.tokenEndpoint,
  });

  final String idTokenHint;
  final String endSessionEndpoint;
  final String authorizationEndpoint;
  final String tokenEndpoint;

  /// Null unless [json] has everything.
  static ProviderSignOut? fromJson(Object? json) {
    if (json is! Map) return null;
    final idTokenHint = json['idTokenHint'];
    final endSession = json['endSessionEndpoint'];
    final authorization = json['authorizationEndpoint'];
    final token = json['tokenEndpoint'];
    if (idTokenHint is! String ||
        idTokenHint.isEmpty ||
        endSession is! String ||
        authorization is! String ||
        token is! String) {
      return null;
    }
    return ProviderSignOut(
      idTokenHint: idTokenHint,
      endSessionEndpoint: endSession,
      authorizationEndpoint: authorization,
      tokenEndpoint: token,
    );
  }
}
