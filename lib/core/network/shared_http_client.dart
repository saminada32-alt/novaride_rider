import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// One long-lived client for the whole app.
///
/// The top-level `http.get/post` calls used everywhere open a brand-new
/// connection (TCP + TLS handshake) for every request. On a slow, high-latency
/// network that handshake costs several seconds per request — and the apps poll
/// every few seconds. Sharing one client lets requests reuse an open
/// connection, which also saves battery and mobile data.
class _KeepAliveClient extends http.BaseClient {
  _KeepAliveClient(this._inner);
  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) => _inner.send(request);

  /// `http.get()` closes the client it used once the call is done. Doing that
  /// to the shared client would throw away the connection pool after every
  /// request — the very thing this class exists to avoid.
  @override
  void close() {}
}

http.Client buildSharedHttpClient() {
  final inner = HttpClient()
    ..idleTimeout = const Duration(seconds: 90)
    ..connectionTimeout = const Duration(seconds: 15)
    ..maxConnectionsPerHost = 6;
  return _KeepAliveClient(IOClient(inner));
}
