/// Thrown when IPWho.org answers with an error, or the request cannot be made.
class IpWhoException implements Exception {
  /// Creates an exception with a human-readable [message].
  IpWhoException(this.message, {this.statusCode, this.code, this.cause});

  /// What went wrong, as reported by the API when it said anything.
  final String message;

  /// The HTTP status code, or null when no reply arrived (timeout, no network).
  final int? statusCode;

  /// The API's error code when it sent one, for example `invalid_api_key`.
  final String? code;

  /// The underlying error for timeouts and client errors; null when keeping it would not be safe.
  final Object? cause;

  @override
  String toString() {
    final status = statusCode == null ? '' : ' (HTTP $statusCode)';
    return 'IpWhoException: $message$status';
  }
}
