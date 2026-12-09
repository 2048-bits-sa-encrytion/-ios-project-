/// Calm user-facing messages for common failure modes. Never surfaces raw
/// exception text, stack traces, or HTTP status codes unless the user
/// explicitly asks for technical details.
class ErrorHandler {
  /// Return a calm message for a network failure.
  static String networkFailure(String? raw) {
    return 'This source didn’t return usable data right now — '
        'try again later or use another tool.';
  }

  /// Return a calm message for a timeout.
  static String timeout() {
    return 'The source took too long to respond — please try again later.';
  }

  /// Return a calm "not found" message.
  static String notFound(String target) {
    return 'No results found for "$target".';
  }

  /// Return a calm message for malformed/unexpected responses.
  static String malformedResponse() {
    return 'The source returned data we couldn’t read — try again later.';
  }

  /// Return a calm message for rate limiting.
  static String rateLimited() {
    return 'That source is rate-limiting us right now — please wait a moment '
        'and try again.';
  }

  /// Format technical details for the "Show technical details" expansion.
  static String technicalDetails(String raw) {
    return 'Technical details:\n$raw';
  }
}
