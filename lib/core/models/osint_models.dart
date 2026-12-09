import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

/// A single OSINT tool definition.
///
/// Each tool is registered in [tool_registry.dart] and executed by the
/// generic [ToolScreen] engine. Tools are backed either by a free public
/// HTTP endpoint or by on-device computation.
class OsintTool {
  final String id;
  final String name;
  final String description;
  final String category;
  final IconData icon;
  final OsintToolType type;
  final String? endpoint; // URL template with {param} placeholders
  final List<ToolParameter> parameters;
  final String resultSummary; // short line shown under the tool name
  final bool isOnDevice;
  final String? disclaimer;

  const OsintTool({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.icon,
    this.type = OsintToolType.api,
    this.endpoint,
    this.parameters = const [],
    this.resultSummary = '',
    this.isOnDevice = false,
    this.disclaimer,
  });

  OsintTool copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    IconData? icon,
    OsintToolType? type,
    String? endpoint,
    List<ToolParameter>? parameters,
    String? resultSummary,
    bool? isOnDevice,
    String? disclaimer,
  }) {
    return OsintTool(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      endpoint: endpoint ?? this.endpoint,
      parameters: parameters ?? this.parameters,
      resultSummary: resultSummary ?? this.resultSummary,
      isOnDevice: isOnDevice ?? this.isOnDevice,
      disclaimer: disclaimer ?? this.disclaimer,
    );
  }

  /// Build the request URL by substituting parameter values into the endpoint.
  String buildUrl(Map<String, String> values) {
    if (endpoint == null) return '';
    var url = endpoint!;
    values.forEach((key, value) {
      url = url.replaceAll('{$key}', Uri.encodeComponent(value));
    });
    return url;
  }
}

enum OsintToolType { api, onDevice, webPage }

/// A single input parameter for a tool.
class ToolParameter {
  final String key;
  final String label;
  final String hint;
  final ToolInputType inputType;
  final bool required;
  final List<String>? options; // for dropdown
  final String? placeholder;

  const ToolParameter({
    required this.key,
    required this.label,
    required this.hint,
    this.inputType = ToolInputType.text,
    this.required = true,
    this.options,
    this.placeholder,
  });
}

enum ToolInputType { text, url, email, number, dropdown, multiline }

/// Result of running a tool. Carries everything the result screen needs.
class OsintResult {
  final String toolId;
  final String toolName;
  final String category;
  final DateTime executedAt;
  final OsintResultStatus status;
  final String? summary; // human-readable one-liner
  final List<ResultField> fields; // key-value pairs for display
  final String? rawText; // full text (JSON or plain) for "show raw"
  final String? downloadableText; // formatted text for export
  final String? errorMessage; // calm user-facing message
  final bool showTechnicalDetails;
  final String? technicalDetails;
  final Map<String, dynamic>? structuredData; // for JSON export

  const OsintResult({
    required this.toolId,
    required this.toolName,
    required this.category,
    required this.executedAt,
    required this.status,
    this.summary,
    this.fields = const [],
    this.rawText,
    this.downloadableText,
    this.errorMessage,
    this.showTechnicalDetails = false,
    this.technicalDetails,
    this.structuredData,
  });

  bool get isSuccess => status == OsintResultStatus.success;
  bool get isNotFound => status == OsintResultStatus.notFound;
  bool get isFailure => status == OsintResultStatus.failure;
  bool get hasFields => fields.isNotEmpty;
}

enum OsintResultStatus { success, notFound, failure }

/// A single key-value field rendered on a result screen.
class ResultField {
  final String label;
  final String value;
  final bool isKey; // if true, this is a section header rather than kv pair
  final bool copyable;
  final IconData? icon;

  const ResultField({
    required this.label,
    required this.value,
    this.isKey = false,
    this.copyable = false,
    this.icon,
  });

  factory ResultField.key(String label) =>
      ResultField(label: label, value: '', isKey: true);

  factory ResultField.value(String label, String value,
      {bool copyable = false, IconData? icon}) {
    return ResultField(
      label: label,
      value: value,
      copyable: copyable,
      icon: icon,
    );
  }
}

/// A category of tools.
class OsintCategory {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;

  const OsintCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.color = AppColors.brand,
  });
}

/// Supported export formats.
enum ExportFormat { text, json, pdf }

/// A security event logged by the on-device monitor.
class SecurityEvent {
  final String id;
  final DateTime timestamp;
  final SecurityEventType type;
  final String title;
  final String description;
  final Map<String, String> details;
  final bool resolved;

  const SecurityEvent({
    required this.id,
    required this.timestamp,
    required this.type,
    required this.title,
    required this.description,
    this.details = const {},
    this.resolved = false,
  });

  SecurityEvent copyWith({bool? resolved}) {
    return SecurityEvent(
      id: id,
      timestamp: timestamp,
      type: type,
      title: title,
      description: description,
      details: details,
      resolved: resolved ?? this.resolved,
    );
  }
}

enum SecurityEventType {
  arpSpoof,
  macDuplicate,
  gatewayReachability,
  dnsChange,
  wifiChange,
  tlsAnomaly,
  generic,
}

/// API response wrapper used by the network service.
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? error;
  final bool isNotFound;
  final int? statusCode;

  const ApiResponse({
    required this.success,
    this.data,
    this.error,
    this.isNotFound = false,
    this.statusCode,
  });

  factory ApiResponse.ok(T data, {int? statusCode}) => ApiResponse(
        success: true,
        data: data,
        statusCode: statusCode,
      );

  factory ApiResponse.notFound([String? error, int? statusCode]) =>
      ApiResponse(
        success: true,
        error: error,
        isNotFound: true,
        statusCode: statusCode,
      );

  factory ApiResponse.fail(String error, {int? statusCode}) =>
      ApiResponse(
        success: false,
        error: error,
        statusCode: statusCode,
      );
}
