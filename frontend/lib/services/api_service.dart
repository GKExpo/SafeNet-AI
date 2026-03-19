import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/dashboard_summary.dart';
import '../models/scan_result.dart';

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiService {
  static const String _baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<ScanResult> scanUrl(String url) async {
    final response = await _post('/api/scan/url', {'value': url});
    return ScanResult.fromJson(response);
  }

  Future<ScanResult> scanMessage(String message) async {
    final response = await _post('/api/scan/message', {'value': message});
    return ScanResult.fromJson(response);
  }

  Future<(String, List<String>)> sendChat(String message, {String? context}) async {
    final response = await _post(
      '/api/chat',
      {
        'message': message,
        'context': context,
      },
    );
    final suggestions = ((response['suggestions'] as List<dynamic>?) ?? [])
        .map((item) => item.toString())
        .toList();
    return (response['reply'] as String? ?? 'No reply available.', suggestions);
  }

  Future<List<ScanResult>> fetchHistory() async {
    final response = await _get('/api/history');
    return (response as List<dynamic>)
        .map((item) => ScanResult.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<DashboardSummary> fetchDashboard() async {
    final response = await _get('/api/dashboard');
    return DashboardSummary.fromJson(response as Map<String, dynamic>);
  }

  Future<void> submitFeedback(String itemId, String verdict) async {
    await _post('/api/feedback', {'item_id': itemId, 'verdict': verdict});
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    final uri = Uri.parse('$_baseUrl$path');
    try {
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      return _decodeObject(response);
    } catch (_) {
      throw ApiException(
        'SafeNet could not reach the backend. Confirm the FastAPI service is running and accessible from your device.',
      );
    }
  }

  Future<dynamic> _get(String path) async {
    final uri = Uri.parse('$_baseUrl$path');
    try {
      final response = await _client.get(uri).timeout(const Duration(seconds: 20));
      return _decode(response);
    } catch (_) {
      throw ApiException(
        'SafeNet could not refresh right now. Pull to try again once the backend is available.',
      );
    }
  }

  dynamic _decode(http.Response response) {
    final body = response.body.isEmpty ? {} : jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = body is Map<String, dynamic> ? body['detail'] : null;
      throw ApiException(detail?.toString() ?? 'The request could not be completed.');
    }
    return body;
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    final decoded = _decode(response);
    return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
  }
}

