import '../storage/storage_keys.dart';
import 'server_addresses.dart';
import 'server_headers.dart';

/// The server settings saved on this phone, read before the first request
/// so that it already goes to the right address, trusting the right
/// certificate and carrying the headers a proxy in front of the server
/// asks for.
class SavedServer {
  const SavedServer({
    this.url,
    this.addresses,
    this.allowSelfSignedCert = false,
    this.headers,
  });

  /// [saved] as `readAllStorage` reads it.
  factory SavedServer.fromStorage(Map<String, String> saved) => SavedServer(
    url: saved[StorageKeys.serverUrl],
    addresses: ServerAddressList.fromStorage(saved),
    allowSelfSignedCert: saved[StorageKeys.allowSelfSignedCert] == 'true',
    headers: ServerHeaders.fromJson(saved[StorageKeys.serverHeaders]),
  );

  /// The server's main address; null without a server.
  final String? url;

  /// Every address of the server; null without one, or to read them when
  /// first asked.
  final ServerAddressList? addresses;

  final bool allowSelfSignedCert;

  /// The extra headers saved with the server, if any.
  final ServerHeaders? headers;
}
