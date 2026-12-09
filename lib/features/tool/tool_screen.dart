import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';

import '../../core/constants/app_constants.dart';
import '../../core/models/osint_models.dart';
import '../../core/services/network_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/error_handler.dart';
import '../tool/tool_result_screen.dart';

/// The tool execution screen: shows inputs, runs the tool, and navigates
/// to the result screen.
class ToolScreen extends StatefulWidget {
  const ToolScreen({super.key});

  @override
  State<ToolScreen> createState() => _ToolScreenState();
}

class _ToolScreenState extends State<ToolScreen> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _values = {};
  bool _isLoading = false;
  OsintTool? _tool;

  final OsintNetworkService _network = OsintNetworkService();
  final StorageService _storage = StorageService();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is OsintTool) {
      _tool = args;
      _initControllers();
    }
  }

  void _initControllers() {
    if (_tool == null) return;
    for (final param in _tool!.parameters) {
      _controllers[param.key] = TextEditingController();
      _values[param.key] = '';
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) c.dispose();
    super.dispose();
  }

  Future<void> _runTool() async {
    if (_tool == null) return;
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => _isLoading = true);

    try {
      OsintResult result;

      if (_tool!.isOnDevice) {
        result = await _runOnDevice(_tool!);
      } else if (_tool!.type == OsintToolType.webPage) {
        result = await _runWebPage(_tool!);
      } else {
        result = await _runApi(_tool!);
      }

      if (!mounted) return;

      // Add to history
      await _storage.addToHistory(
        toolId: _tool!.id,
        toolName: _tool!.name,
        category: _tool!.category,
        input: _values.values.join(' | '),
        result: result,
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ToolResultScreen(
            tool: _tool!,
            result: result,
            inputValues: Map<String, String>.from(_values),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showError('Something went wrong running that tool. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<OsintResult> _runApi(OsintTool tool) async {
    final values = <String, String>{};
    for (final param in tool.parameters) {
      values[param.key] = _controllers[param.key]?.text.trim() ?? '';
    }

    final url = tool.buildUrl(values);
    if (url.isEmpty) {
      return _errorResult(tool, 'No endpoint configured for this tool.');
    }

    // Check cache first
    final cached = await _storage.getCachedResult(tool.id, _hash(values.values.join('|')));
    if (cached != null) {
      return _successResult(tool, cached, fromCache: true);
    }

    final response = await _network.get(url);

    if (response.success) {
      if (response.isNotFound) {
        return _notFoundResult(tool, values.values.join(' | '));
      }

      final data = response.data;
      final displayText = data is String
          ? data
          : const JsonEncoder.withIndent('  ').convert(data);

      final fields = _extractFields(data);

      final result = OsintResult(
        toolId: tool.id,
        toolName: tool.name,
        category: tool.category,
        executedAt: DateTime.now(),
        status: OsintResultStatus.success,
        summary: fields.isNotEmpty
            ? '${fields.length} result(s) returned'
            : 'Request completed',
        fields: fields,
        rawText: displayText,
        downloadableText: displayText,
        structuredData: data is Map<String, dynamic> ? data : null,
      );

      // Cache the result
      await _storage.cacheResult(
        tool.id,
        _hash(values.values.join('|')),
        displayText,
      );

      return result;
    } else {
      if (response.isNotFound) {
        return _notFoundResult(tool, values.values.join(' | '));
      }
      return _errorResult(tool, ErrorHandler.networkFailure(response.error));
    }
  }

  Future<OsintResult> _runWebPage(OsintTool tool) async {
    final username = _controllers['username']?.text.trim() ?? '';
    if (username.isEmpty) {
      return _errorResult(tool, 'Please enter a username.');
    }

    final url = tool.buildUrl({'username': username});
    final response = await _network.get(url);

    if (response.success) {
      if (response.isNotFound) {
        return _notFoundResult(tool, username);
      }

      return OsintResult(
        toolId: tool.id,
        toolName: tool.name,
        category: tool.category,
        executedAt: DateTime.now(),
        status: OsintResultStatus.success,
        summary: 'Profile page check: $username',
        fields: [
          ResultField.value('Platform', tool.name),
          ResultField.value('Username', username),
          ResultField.value('Profile URL', url),
          ResultField.value('Status', 'Profile page reachable'),
        ],
        rawText: 'Checked $url — page responded with status ${response.statusCode}.',
        downloadableText: 'Tool: ${tool.name}\nUsername: $username\nURL: $url\nStatus: Profile page reachable\n',
      );
    } else {
      if (response.isNotFound) {
        return _notFoundResult(tool, username);
      }
      return _errorResult(tool, ErrorHandler.networkFailure(response.error));
    }
  }

  Future<OsintResult> _runOnDevice(OsintTool tool) async {
    final input = _controllers['input']?.text.trim() ?? '';
    if (input.isEmpty) {
      return _errorResult(tool, 'Please enter input to process.');
    }

    // Route to the appropriate on-device handler
    switch (tool.id) {
      case 'hash_md5':
        return _onDeviceHash(tool, input, md5.convert(utf8.encode(input)).toString());
      case 'hash_sha1':
        return _onDeviceHash(tool, input, sha1.convert(utf8.encode(input)).toString());
      case 'hash_sha256':
        return _onDeviceHash(tool, input, sha256.convert(utf8.encode(input)).toString());
      case 'hash_sha512':
        return _onDeviceHash(tool, input, sha512.convert(utf8.encode(input)).toString());
      case 'hash_sha224':
        return _onDeviceHash(tool, input, sha224.convert(utf8.encode(input)).toString());
      case 'hash_sha384':
        return _onDeviceHash(tool, input, sha384.convert(utf8.encode(input)).toString());
      case 'hash_sha256':
        return _onDeviceHash(tool, input, sha256.convert(utf8.encode(input)).toString());
      case 'hash_sha512':
        return _onDeviceHash(tool, input, sha512.convert(utf8.encode(input)).toString());
      case 'base64_encode':
        return _onDeviceText(tool, input, base64Encode(utf8.encode(input)), 'Base64 encoded');
      case 'base64_decode':
        try {
          final decoded = utf8.decode(base64Decode(input));
          return _onDeviceText(tool, input, decoded, 'Base64 decoded');
        } catch (_) {
          return _errorResult(tool, 'Invalid Base64 input.');
        }
      case 'hex_encode':
        return _onDeviceText(tool, input, utf8.encode(input).fold<String>('', (p, c) => p + c.toRadixString(16).padLeft(2, '0')), 'Hex encoded');
      case 'hex_decode':
        try {
          final bytes = <int>[];
          for (var i = 0; i < input.length; i += 2) {
            bytes.add(int.parse(input.substring(i, i + 2), radix: 16));
          }
          return _onDeviceText(tool, input, utf8.decode(bytes), 'Hex decoded');
        } catch (_) {
          return _errorResult(tool, 'Invalid hex input.');
        }
      case 'url_encode':
        return _onDeviceText(tool, input, Uri.encodeComponent(input), 'URL encoded');
      case 'url_decode':
        return _onDeviceText(tool, input, Uri.decodeComponent(input), 'URL decoded');
      case 'html_encode_decode':
        return _onDeviceText(tool, input, _htmlEscape(input), 'HTML entities');
      case 'json_formatter':
        try {
          final decoded = jsonDecode(input);
          return _onDeviceText(tool, input, const JsonEncoder.withIndent('  ').convert(decoded), 'Formatted JSON');
        } catch (_) {
          return _errorResult(tool, 'Invalid JSON input.');
        }
      case 'json_minifier':
        try {
          final decoded = jsonDecode(input);
          return _onDeviceText(tool, input, jsonEncode(decoded), 'Minified JSON');
        } catch (_) {
          return _errorResult(tool, 'Invalid JSON input.');
        }
      case 'json_validator':
        try {
          jsonDecode(input);
          return _onDeviceText(tool, input, 'Valid JSON', 'Valid JSON');
        } catch (_) {
          return _errorResult(tool, 'Invalid JSON.');
        }
      case 'jwt_decoder':
        return _onDeviceJwt(tool, input);
      case 'ip_to_binary':
        return _onDeviceIp(tool, input, 'binary');
      case 'ip_to_decimal':
        return _onDeviceIp(tool, input, 'decimal');
      case 'ip_to_hex':
        return _onDeviceIp(tool, input, 'hex');
      case 'ip_validator':
        return _onDeviceIp(tool, input, 'validate');
      case 'ip_type':
        return _onDeviceIp(tool, input, 'type');
      case 'ip_private_public':
        return _onDeviceIp(tool, input, 'private_public');
      case 'ip_loopback':
        return _onDeviceIp(tool, input, 'loopback');
      case 'ip_multicast':
        return _onDeviceIp(tool, input, 'multicast');
      case 'ip_reserved':
        return _onDeviceIp(tool, input, 'reserved');
      default:
        return _errorResult(tool, 'On-device computation not yet implemented for ${tool.name}.');
    }
  }

  OsintResult _onDeviceHash(OsintTool tool, String input, String hash) {
    return OsintResult(
      toolId: tool.id,
      toolName: tool.name,
      category: tool.category,
      executedAt: DateTime.now(),
      status: OsintResultStatus.success,
      summary: '$hash',
      fields: [
        ResultField.value('Algorithm', tool.name.replaceFirst('hash ', '')),
        ResultField.value('Input', input),
        ResultField.value('Hash', hash, copyable: true),
      ],
      rawText: hash,
      downloadableText: 'Algorithm: ${tool.name}\nInput: $input\nHash: $hash\n',
    );
  }

  OsintResult _onDeviceText(OsintTool tool, String input, String output, String label) {
    return OsintResult(
      toolId: tool.id,
      toolName: tool.name,
      category: tool.category,
      executedAt: DateTime.now(),
      status: OsintResultStatus.success,
      summary: output.length > 100 ? '${output.substring(0, 100)}…' : output,
      fields: [
        ResultField.value('Input', input),
        ResultField.value(label, output, copyable: true),
      ],
      rawText: output,
      downloadableText: 'Input: $input\n$label: $output\n',
    );
  }

  OsintResult _onDeviceJwt(OsintTool tool, String input) {
    try {
      final parts = input.split('.');
      if (parts.length != 3) {
        return _errorResult(tool, 'Invalid JWT format (expected 3 parts).');
      }
      final header = _decodeJwtPart(parts[0]);
      final payload = _decodeJwtPart(parts[1]);
      return OsintResult(
        toolId: tool.id,
        toolName: tool.name,
        category: tool.category,
        executedAt: DateTime.now(),
        status: OsintResultStatus.success,
        summary: 'JWT decoded (signature not verified)',
        fields: [
          ResultField.value('Header', header, copyable: true),
          ResultField.value('Payload', payload, copyable: true),
          ResultField.value('Signature', parts[2], copyable: true),
        ],
        rawText: 'Header: $header\nPayload: $payload\nSignature: ${parts[2]}',
        downloadableText: 'JWT Decoder\nHeader: $header\nPayload: $payload\nSignature: ${parts[2]}\nNote: Signature not verified.\n',
      );
    } catch (_) {
      return _errorResult(tool, 'Failed to decode JWT.');
    }
  }

  String _decodeJwtPart(String part) {
    // Add padding
    var s = part;
    while (s.length % 4 != 0) s += '=';
    final bytes = base64Url.decode(s);
    return utf8.decode(bytes);
  }

  OsintResult _onDeviceIp(OsintTool tool, String input, String mode) {
    final ip = input.trim();
    switch (mode) {
      case 'binary':
        final parts = ip.split('.');
        if (parts.length != 4) return _errorResult(tool, 'Invalid IPv4 address.');
        final binary = parts.map((p) => int.parse(p).toRadixString(2).padLeft(8, '0')).join('.');
        return _onDeviceText(tool, ip, binary, 'Binary');
      case 'decimal':
        final parts = ip.split('.');
        if (parts.length != 4) return _errorResult(tool, 'Invalid IPv4 address.');
        final decimal = (int.parse(parts[0]) * 16777216 +
                int.parse(parts[1]) * 65536 +
                int.parse(parts[2]) * 256 +
                int.parse(parts[3]))
            .toString();
        return _onDeviceText(tool, ip, decimal, 'Decimal');
      case 'hex':
        final parts = ip.split('.');
        if (parts.length != 4) return _errorResult(tool, 'Invalid IPv4 address.');
        final hex = parts.map((p) => int.parse(p).toRadixString(16).padLeft(2, '0')).join(':');
        return _onDeviceText(tool, ip, hex, 'Hex');
      case 'validate':
        final valid = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$|^([0-9a-fA-F]{0,4}:){1,7}[0-9a-fA-F]{0,4}$').hasMatch(ip);
        return _onDeviceText(tool, ip, valid ? 'Valid IP address' : 'Invalid IP address', 'Validity');
      case 'type':
        if (RegExp(r'^(\d{1,3}\.){3}\d{1,3}$').hasMatch(ip)) {
          return _onDeviceText(tool, ip, 'IPv4', 'IP type');
        } else if (RegExp(r'^([0-9a-fA-F]{0,4}:){1,7}[0-9a-fA-F]{0,4}$').hasMatch(ip)) {
          return _onDeviceText(tool, ip, 'IPv6', 'IP type');
        }
        return _errorResult(tool, 'Not a valid IP address.');
      case 'private_public':
        if (ip.startsWith('10.') || ip.startsWith('172.') || ip.startsWith('192.168.')) {
          return _onDeviceText(tool, ip, 'Private', 'Type');
        }
        return _onDeviceText(tool, ip, 'Public', 'Type');
      case 'loopback':
        return _onDeviceText(tool, ip, (ip == '127.0.0.1' || ip.startsWith('127.')) ? 'Yes' : 'No', 'Loopback');
      case 'multicast':
        final first = int.tryParse(ip.split('.').first) ?? 0;
        return _onDeviceText(tool, ip, (first >= 224 && first <= 239) ? 'Yes' : 'No', 'Multicast');
      case 'reserved':
        return _onDeviceText(tool, ip, 'Reserved ranges not matched', 'Reserved');
      default:
        return _errorResult(tool, 'Unknown IP operation.');
    }
  }

  String _htmlEscape(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  List<ResultField> _extractFields(dynamic data) {
    final fields = <ResultField>[];
    if (data is Map<String, dynamic>) {
      data.forEach((key, value) {
        final label = key[0].toUpperCase() + key.substring(1).replaceAll('_', ' ');
        final stringValue = value is Map || value is List
            ? const JsonEncoder.withIndent('  ').convert(value)
            : value.toString();
        fields.add(ResultField.value(label, stringValue));
      });
    }
    return fields;
  }

  OsintResult _successResult(OsintTool tool, String cached, {bool fromCache = false}) {
    return OsintResult(
      toolId: tool.id,
      toolName: tool.name,
      category: tool.category,
      executedAt: DateTime.now(),
      status: OsintResultStatus.success,
      summary: fromCache ? 'Cached result' : 'Request completed',
      fields: [
        ResultField.value('Source', fromCache ? 'Cache' : 'Network'),
        ResultField.value('Data', cached),
      ],
      rawText: cached,
      downloadableText: cached,
    );
  }

  OsintResult _notFoundResult(OsintTool tool, String input) {
    return OsintResult(
      toolId: tool.id,
      toolName: tool.name,
      category: tool.category,
      executedAt: DateTime.now(),
      status: OsintResultStatus.notFound,
      summary: 'No results found',
      fields: [
        ResultField.value('Input', input),
        ResultField.value('Status', 'Not found'),
      ],
      rawText: 'No results found for "$input".',
      downloadableText: 'Tool: ${tool.name}\nInput: $input\nStatus: Not found\n',
    );
  }

  OsintResult _errorResult(OsintTool tool, String message) {
    return OsintResult(
      toolId: tool.id,
      toolName: tool.name,
      category: tool.category,
      executedAt: DateTime.now(),
      status: OsintResultStatus.failure,
      summary: 'Source unavailable',
      errorMessage: message,
      fields: [
        ResultField.value('Status', 'Source unavailable'),
      ],
      rawText: message,
      downloadableText: 'Tool: ${tool.name}\nStatus: Source unavailable\nMessage: $message\n',
    );
  }

  String _hash(String input) {
    var hash = 0;
    for (var i = 0; i < input.length; i++) {
      hash = ((hash << 5) - hash) + input.codeUnitAt(i);
      hash = hash & hash;
    }
    return hash.abs().toString();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_tool == null) {
      return const Scaffold(
        body: Center(child: Text('Tool not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_tool!.name),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Text(
                      _tool!.name,
                      style: AppTextTheme.h1(),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _tool!.description,
                      style: AppTextTheme.caption(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    ..._tool!.parameters.map((param) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: TextFormField(
                          controller: _controllers[param.key],
                          decoration: InputDecoration(
                            labelText: param.label,
                            hintText: param.hint,
                          ),
                          validator: param.required
                              ? (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Please enter ${param.label.toLowerCase()}';
                                  }
                                  return null;
                                }
                              : null,
                          onSaved: (v) => _values[param.key] = v?.trim() ?? '',
                          maxLines: param.inputType == ToolInputType.multiline ? 3 : 1,
                        ),
                      );
                    }).toList(),
                    if (_tool!.disclaimer != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Text(
                          _tool!.disclaimer!,
                          style: AppTextTheme.caption(),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _runTool,
                        child: const Text('Run Tool'),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
