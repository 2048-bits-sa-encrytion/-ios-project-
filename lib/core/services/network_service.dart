import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/osint_models.dart';

/// A resilient HTTP client for OSINT lookups.
///
/// Every call is wrapped, timed out, and isolated. A failure in one call
/// never propagates to crash the app. 404s and "not found" are treated as
/// normal valid outcomes, not errors.
class OsintNetworkService {
  static final OsintNetworkService _instance = OsintNetworkService._internal();
  factory OsintNetworkService() => _instance;
  OsintNetworkService._internal();

  final http.Client _client = http.Client();

  // Default timeout for all requests. Free endpoints can be slow.
  static const Duration _defaultTimeout = Duration(seconds: 15);

  // Per-endpoint rate-limit timestamps to avoid hammering free sources.
  final Map<String, DateTime> _lastCallByEndpoint = {};

  /// Minimum interval between calls to the same host (seconds).
  static const int _minIntervalSeconds = 2;

  /// Make a GET request with full error handling.
  ///
  /// Returns [ApiResponse] where:
  /// - [ApiResponse.success] is true for 2xx and 404 (not found treated as OK)
  /// - [ApiResponse.success] is false for network failures, timeouts, 5xx, etc.
  /// - [ApiResponse.isNotFound] is true when the server returned 404
  Future<ApiResponse<dynamic>> get(
    String url, {
    Duration? timeout,
    Map<String, String>? headers,
  }) async {
    final resolvedTimeout = timeout ?? _defaultTimeout;

    // Rate-limit check per host
    final host = Uri.parse(url).host;
    final now = DateTime.now();
    if (_lastCallByEndpoint.containsKey(host)) {
      final last = _lastCallByEndpoint[host]!;
      final elapsed = now.difference(last).inSeconds;
      if (elapsed < _minIntervalSeconds) {
        await Future.delayed(
          Duration(seconds: _minIntervalSeconds - elapsed),
        );
      }
    }
    _lastCallByEndpoint[host] = DateTime.now();

    final combinedHeaders = <String, String>{
      'Accept': '*/*',
      'User-Agent': 'OSINT-Toolkit/1.0 (https://github.com/2048-bits-sa-encrytion/-ios-project-)',
      ...?headers,
    };

    try {
      final response = await _client
          .get(Uri.parse(url), headers: combinedHeaders)
          .timeout(resolvedTimeout);

      // 404 is a valid "not found" outcome, not an error
      if (response.statusCode == 404) {
        return ApiResponse.notFound(
          'Not found (404)',
          response.statusCode,
        );
      }

      // 2xx: success
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final body = response.body;
        final parsed = _tryParseJson(body);
        return ApiResponse.ok(parsed ?? body, statusCode: response.statusCode);
      }

      // 3xx: redirect - follow manually by returning body
      if (response.statusCode >= 300 && response.statusCode < 400) {
        return ApiResponse.ok(response.body, statusCode: response.statusCode);
      }

      // 4xx other than 404: client error, treat as not found / no data
      if (response.statusCode >= 400 && response.statusCode < 500) {
        return ApiResponse.notFound(
          'No data returned (${response.statusCode})',
          response.statusCode,
        );
      }

      // 5xx: server error
      return ApiResponse.fail(
        'Server error (${response.statusCode})',
        statusCode: response.statusCode,
      );
    } on http.ClientException catch (e) {
      return ApiResponse.fail('Network error: ${_cleanMessage(e.toString())}');
    } on FormatException catch (e) {
      return ApiResponse.fail('Invalid response format: ${_cleanMessage(e.toString())}');
    } on TimeoutException catch (_) {
      return ApiResponse.fail('Request timed out after ${resolvedTimeout.inSeconds}s');
    } on SocketException catch (e) {
      return ApiResponse.fail('Connection failed: ${_cleanMessage(e.toString())}');
    } on Error catch (e) {
      return ApiResponse.fail('Unexpected error: ${_cleanMessage(e.toString())}');
    } catch (e) {
      return ApiResponse.fail('Request failed: ${_cleanMessage(e.toString())}');
    }
  }

  /// Make a GET request and return the raw string body.
  Future<ApiResponse<String>> getString(
    String url, {
    Duration? timeout,
    Map<String, String>? headers,
  }) async {
    final response = await get(url, timeout: timeout, headers: headers);
    if (!response.success) {
      return ApiResponse.fail(response.error ?? 'Request failed',
          statusCode: response.statusCode);
    }
    final data = response.data;
    final body = data is String ? data : jsonEncode(data);
    return ApiResponse.ok(body, statusCode: response.statusCode);
  }

  /// Try to parse JSON, return null if it's not valid JSON.
  dynamic _tryParseJson(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
      try {
        return jsonDecode(trimmed);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Clean up exception messages so they never leak to the user as-is.
  String _cleanMessage(String message) {
    return message
        .replaceAll(RegExp(r'\[.*?\]'), '')
        .replaceAll(RegExp(r'\{.*?\}'), '')
        .trim();
  }

  void dispose() {
    _client.close();
  }
}
