import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// HTTP client that talks DIRECTLY to the backend, bypassing any system
/// proxy/VPN on the phone.
///
/// Why: Dart's default HttpClient routes requests through the phone's
/// system proxy (WiFi proxy or VPN app). A proxy can never reach the
/// phone's own loopback (127.0.0.1 via adb reverse), so every backend
/// call fails with a SocketException — while the browser still works,
/// because browsers bypass proxies for localhost. That is exactly the
/// "Unable to connect to AI server" failure: backend healthy, URL right,
/// reverse mapping in place, yet the app cannot connect.
class DirectHttpClient {
  static http.Client create({Duration? connectionTimeout}) {
    final ioClient = HttpClient();
    ioClient.findProxy = (uri) => 'DIRECT';
    if (connectionTimeout != null) {
      ioClient.connectionTimeout = connectionTimeout;
    }
    return IOClient(ioClient);
  }
}
