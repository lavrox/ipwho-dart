import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'exceptions.dart';
import 'models.dart';

/// Client for the IPWho.org IP geolocation API.
///
/// The key is sent in the `X-API-Key` header, never in the URL.
class IpWho {
  /// Creates a client for [apiKey].
  ///
  /// Pass [client] to share an `http.Client` (or to test); the caller then owns
  /// it and [close] leaves it open. [baseUrl] only needs changing for a proxy.
  IpWho(
    String apiKey, {
    String baseUrl = 'https://api.ipwho.org',
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  })  : _apiKey = _checkedKey(apiKey),
        _baseUrl = baseUrl.replaceAll(RegExp(r'/+$'), ''),
        _client = client ?? http.Client(),
        _ownsClient = client == null;

  /// Trims [key] and rejects an empty one or one with characters that cannot go in an HTTP header,
  /// so a bad key fails here, with a message that does not repeat it.
  static String _checkedKey(String key) {
    final trimmed = key.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('The IPWho.org API key is empty.');
    }
    if (!RegExp(r'^[\x21-\x7E]+$').hasMatch(trimmed)) {
      throw ArgumentError(
          'The IPWho.org API key has a space, a line break or another character that cannot be sent in an HTTP header.');
    }
    return trimmed;
  }

  /// True when compiled for the browser, where the browser sets the User-Agent itself.
  static const bool _isWeb = bool.fromEnvironment('dart.library.js_interop');

  final String _apiKey;
  final String _baseUrl;
  final http.Client _client;
  final bool _ownsClient;

  /// How long to wait for each request.
  final Duration timeout;

  /// Looks up one IPv4 or IPv6 address (`GET /ip/{ip}`).
  ///
  /// [fields] limits the reply to some top-level objects, for example
  /// `['geoLocation', 'connection']`; the others are then null in the result.
  /// Throws [IpWhoException] for a reserved or malformed address, a rejected
  /// key, a reached limit or a network failure.
  Future<IpData> lookup(String ip, {List<String>? fields}) async {
    final body = await _get('/ip/${Uri.encodeComponent(ip)}', fields);
    return _data(body);
  }

  /// Looks up the address the request comes from (`GET /me`).
  Future<IpData> me({List<String>? fields}) async {
    final body = await _get('/me', fields);
    return _data(body);
  }

  /// Looks up several addresses in one request (`GET /bulk/{a,b,c}`).
  ///
  /// Returns one [BulkItem] per address, in request order. An address that
  /// cannot be looked up comes back as an item with `success == false`; it does
  /// not throw.
  Future<List<BulkItem>> bulk(List<String> ips) async {
    if (ips.isEmpty) {
      throw ArgumentError.value(ips, 'ips', 'Pass at least one address.');
    }
    final path = '/bulk/${ips.map(Uri.encodeComponent).join(',')}';
    final body = await _get(path, null);
    final data = body['data'];
    final rows = data is Map ? data['responseArray'] : null;
    if (rows is! List) {
      throw IpWhoException('Unexpected bulk reply: no responseArray',
          statusCode: 200);
    }
    return [
      for (final row in rows)
        if (row is Map) BulkItem.fromJson(row.cast<String, Object?>()),
    ];
  }

  /// Closes the underlying `http.Client` if this object created it.
  void close() {
    if (_ownsClient) _client.close();
  }

  IpData _data(Map<String, Object?> body) {
    final data = body['data'];
    if (data is! Map) {
      throw IpWhoException('Unexpected reply: no data', statusCode: 200);
    }
    return IpData.fromJson(data.cast<String, Object?>());
  }

  Future<Map<String, Object?>> _get(String path, List<String>? fields) async {
    var uri = Uri.parse('$_baseUrl$path');
    if (fields != null && fields.isNotEmpty) {
      uri = uri.replace(queryParameters: {'get': fields.join(',')});
    }

    final http.Response response;
    try {
      response = await _client.get(uri, headers: {
        'X-API-Key': _apiKey,
        'Accept': 'application/json',
        if (!_isWeb) 'User-Agent': 'ipwho-dart/0.1.0',
      }).timeout(timeout);
    } on Exception catch (error) {
      // Only the error type goes in the message, and only the errors that carry nothing but
      // network facts are kept as the cause.
      throw IpWhoException(
        'The IPWho.org request failed: ${error.runtimeType}',
        cause: error is TimeoutException || error is http.ClientException
            ? error
            : null,
      );
    }

    Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      decoded = null;
    }
    final body =
        decoded is Map ? decoded.cast<String, Object?>() : <String, Object?>{};

    // An error reply has no "data": {success: false, message} for a reserved or
    // malformed address (HTTP 404), {error: "invalid_api_key"} for a bad key.
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        body['success'] == false ||
        (body['success'] == null && body['error'] != null)) {
      final code = body['error'];
      final message = body['message'];
      throw IpWhoException(
        message is String
            ? message
            : code is String
                ? code
                : 'Unexpected reply',
        statusCode: response.statusCode,
        code: code is String ? code : null,
      );
    }
    return body;
  }
}
