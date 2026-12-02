import 'package:http/http.dart' as http;
import 'package:http/browser_client.dart';

/// Web client. The browser owns the cookie jar, so cross-origin requests must
/// opt in to sending credentials (the Laravel session cookie).
http.Client createHttpClient() {
  final client = BrowserClient();
  client.withCredentials = true;
  return client;
}
