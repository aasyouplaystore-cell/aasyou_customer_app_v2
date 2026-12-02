// A fake network for the screenshot harness: every dart:io HttpClient the app creates (Dio in
// lib/config/api_base_helper.dart, the connectivity probe in lib/config/connectivity_service.dart,
// NetworkImage, package:http) is answered in memory by a [ShotBackend], so the real repositories and
// blocs run unchanged against canned JSON and nothing leaves the machine.
//
// Install with `HttpOverrides.global = ShotHttpOverrides(backend)` in setUpAll (after the test binding
// has installed its own overrides, which answer every request with HTTP 400).
//
// Dio's IOHttpClientAdapter uses: HttpClient.openUrl / connectionTimeout / idleTimeout, request.headers.set,
// followRedirects / maxRedirects / persistentConnection, addStream, close, abort; response headers.forEach,
// the byte stream, statusCode, isRedirect, redirects, reasonPhrase. package:http and NetworkImage also read
// contentLength and compressionState. Everything else falls through to noSuchMethod.
//
// Keep each JSON body under 50 KB: above that Dio's BackgroundTransformer decodes in an isolate, which a
// fake-async widget test never lets finish.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// One request as the backend sees it.
class ShotRequest {
  ShotRequest(this.method, this.uri, this.headers, this.body);

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final List<int> body;

  /// Path below `/api/` (e.g. `user/cart`); the full path for other hosts.
  String get apiPath {
    final p = uri.path;
    final i = p.indexOf('/api/');
    return i >= 0 ? p.substring(i + 5) : p.replaceFirst(RegExp('^/'), '');
  }

  /// The body decoded as JSON (empty map when it is not JSON).
  Map<String, dynamic> get jsonBody {
    try {
      final decoded = jsonDecode(utf8.decode(body));
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      return <String, dynamic>{};
    }
  }

  @override
  String toString() => '$method ${uri.path}${uri.hasQuery ? '?${uri.query}' : ''}';
}

/// A canned answer.
class ShotResponse {
  ShotResponse(this.status, this.body, {this.contentType = 'application/json; charset=utf-8'});

  /// [json] encoded as UTF-8 JSON (throws when it is 50 KB or more, see the file header).
  factory ShotResponse.json(Object? json, {int status = 200}) {
    final bytes = utf8.encode(jsonEncode(json));
    if (bytes.length >= 50 * 1024) {
      throw StateError('Shot fixture is ${bytes.length} bytes; keep it under 50 KB (Dio decodes larger '
          'bodies in an isolate that never finishes in a widget test).');
    }
    return ShotResponse(status, bytes);
  }

  final int status;
  final List<int> body;
  final String contentType;
}

/// Answers a request, or returns null when it has no fixture.
typedef ShotHandler = ShotResponse? Function(ShotRequest request);

/// Routes requests to handlers by method + API path pattern and keeps a log of what was asked.
class ShotBackend {
  final List<(String method, RegExp path, ShotHandler handler)> _routes = [];

  /// Every request, in order.
  final List<ShotRequest> requests = [];

  /// Requests no route answered (they got a 404 JSON error).
  final List<ShotRequest> unmatched = [];

  /// Adds a route. [method] is `GET`/`POST`/... or `*`; [path] matches the whole [ShotRequest.apiPath].
  void on(String method, String path, ShotHandler handler) {
    _routes.add((method.toUpperCase(), RegExp('^$path\$'), handler));
  }

  /// Shorthand for a GET that always answers [json] (built fresh per request).
  void getJson(String path, Object? Function() json) => on('GET', path, (_) => ShotResponse.json(json()));

  ShotResponse handle(ShotRequest request) {
    requests.add(request);
    final path = request.apiPath;
    // Later routes win, so a screen can override a default.
    for (final (method, pattern, handler) in _routes.reversed) {
      if ((method == '*' || method == request.method) && pattern.hasMatch(path)) {
        final response = handler(request);
        if (response != null) return response;
      }
    }
    unmatched.add(request);
    return ShotResponse.json({'success': false, 'message': 'No shot fixture for ${request.method} $path'},
        status: 404);
  }
}

/// Installs [backend] as the answer to every HttpClient the app creates.
class ShotHttpOverrides extends HttpOverrides {
  ShotHttpOverrides(this.backend);

  final ShotBackend backend;

  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient(backend);
}

class _FakeHttpClient implements HttpClient {
  _FakeHttpClient(this.backend);

  final ShotBackend backend;

  @override
  Duration? connectionTimeout;

  @override
  Duration idleTimeout = const Duration(seconds: 15);

  @override
  bool autoUncompress = true;

  @override
  String? userAgent;

  @override
  int? maxConnectionsPerHost;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async => _FakeRequest(backend, method, url);

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);

  @override
  Future<HttpClientRequest> putUrl(Uri url) => openUrl('PUT', url);

  @override
  Future<HttpClientRequest> deleteUrl(Uri url) => openUrl('DELETE', url);

  @override
  Future<HttpClientRequest> patchUrl(Uri url) => openUrl('PATCH', url);

  @override
  Future<HttpClientRequest> headUrl(Uri url) => openUrl('HEAD', url);

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHeaders implements HttpHeaders {
  final Map<String, List<String>> _values = {};

  @override
  bool chunkedTransferEncoding = false;

  @override
  int contentLength = -1;

  @override
  ContentType? contentType;

  @override
  bool persistentConnection = true;

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _values[name.toLowerCase()] = [value.toString()];
  }

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    _values.putIfAbsent(name.toLowerCase(), () => []).add(value.toString());
  }

  @override
  void remove(String name, Object value) => _values[name.toLowerCase()]?.remove(value.toString());

  @override
  void removeAll(String name) => _values.remove(name.toLowerCase());

  @override
  List<String>? operator [](String name) => _values[name.toLowerCase()];

  @override
  String? value(String name) => _values[name.toLowerCase()]?.join(',');

  @override
  void forEach(void Function(String name, List<String> values) action) => _values.forEach(action);

  @override
  void clear() => _values.clear();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRequest implements HttpClientRequest {
  _FakeRequest(this.backend, this.method, this.uri);

  final ShotBackend backend;

  @override
  final String method;

  @override
  final Uri uri;

  @override
  final HttpHeaders headers = _FakeHeaders();

  final List<int> _body = [];
  final Completer<HttpClientResponse> _done = Completer<HttpClientResponse>();

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  bool persistentConnection = true;

  @override
  bool bufferOutput = true;

  @override
  int contentLength = -1;

  @override
  Encoding encoding = utf8;

  @override
  List<Cookie> get cookies => [];

  @override
  HttpConnectionInfo? get connectionInfo => null;

  @override
  void add(List<int> data) => _body.addAll(data);

  @override
  void write(Object? object) => _body.addAll(encoding.encode('$object'));

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.forEach(_body.addAll);

  @override
  Future<void> flush() async {}

  @override
  Future<HttpClientResponse> close() {
    if (!_done.isCompleted) {
      final h = <String, String>{};
      headers.forEach((k, v) => h[k] = v.join(','));
      final response = backend.handle(ShotRequest(method, uri, h, List<int>.unmodifiable(_body)));
      _done.complete(_FakeResponse(response));
    }
    return _done.future;
  }

  @override
  Future<HttpClientResponse> get done => _done.future;

  @override
  void abort([Object? exception, StackTrace? stackTrace]) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeResponse extends Stream<List<int>> implements HttpClientResponse {
  _FakeResponse(this._response) {
    headers.set('content-type', _response.contentType);
    headers.set('content-length', _response.body.length);
    headers.contentLength = _response.body.length;
  }

  final ShotResponse _response;

  @override
  final HttpHeaders headers = _FakeHeaders();

  @override
  int get statusCode => _response.status;

  @override
  String get reasonPhrase => switch (_response.status) {
        200 => 'OK',
        204 => 'No Content',
        404 => 'Not Found',
        _ => 'Status ${_response.status}',
      };

  @override
  int get contentLength => _response.body.length;

  @override
  HttpClientResponseCompressionState get compressionState => HttpClientResponseCompressionState.notCompressed;

  @override
  bool get isRedirect => false;

  @override
  List<RedirectInfo> get redirects => const [];

  @override
  bool get persistentConnection => true;

  @override
  List<Cookie> get cookies => const [];

  @override
  X509Certificate? get certificate => null;

  @override
  HttpConnectionInfo? get connectionInfo => null;

  @override
  StreamSubscription<List<int>> listen(void Function(List<int> event)? onData,
          {Function? onError, void Function()? onDone, bool? cancelOnError}) =>
      // Dio casts the chunks to Uint8List, so never hand it a plain List<int>.
      Stream<List<int>>.fromIterable([Uint8List.fromList(_response.body)])
          .listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
