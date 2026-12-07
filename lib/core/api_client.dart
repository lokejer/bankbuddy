import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/balance.dart';
import '../models/categories.dart';
import '../models/heatmap.dart';
import '../models/summary.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  // null when the request never reached the server
  final int? statusCode;

  @override
  String toString() => message;
}

// one place for every backend call so screens stay free of http details
// the http client is injectable so tests can swap in a MockClient
class ApiClient {
  ApiClient({required this.baseUrl, required this.sessionId, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final String sessionId;
  final http.Client _client;

  Future<Map<String, MonthSummary>> fetchSummary() async => parseSummary(await _getJson('/summary'));

  Future<List<Candle>> fetchCandles(List<String> months) async =>
      parseCandles(await _getJson('/candlestick', {'months': months.join(',')}));

  Future<HeatMonth> fetchHeatmap(String month) async =>
      parseHeatmap(month, await _getJson('/heatmap', {'month': month}));

  Future<List<CategoryTotal>> fetchCategories(String month) async =>
      parseCategories(await _getJson('/categories', {'month': month}));

  // uploads a pdf and returns the statement month the backend read from it
  Future<String> uploadStatement({required List<int> bytes, required String filename}) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/upload'))
      ..fields['session_id'] = sessionId
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
    final http.Response res;
    try {
      res = await http.Response.fromStream(await _client.send(request));
    } catch (e) {
      throw ApiException('Connection error: $e');
    }
    if (res.statusCode == 200) {
      try {
        return (jsonDecode(res.body) as Map<String, dynamic>)['month'] as String;
      } catch (_) {
        throw const ApiException('Upload failed. Please try again.', statusCode: 200);
      }
    }
    throw ApiException(_detail(res.body) ?? 'Upload failed: ${res.body}', statusCode: res.statusCode);
  }

  Future<Map<String, dynamic>> _getJson(String path, [Map<String, String> query = const {}]) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: {'session_id': sessionId, ...query});
    final http.Response res;
    try {
      res = await _client.get(uri);
    } catch (e) {
      throw ApiException('Connection error: $e');
    }
    if (res.statusCode != 200) {
      throw ApiException(_detail(res.body) ?? "Couldn't load this view.", statusCode: res.statusCode);
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // fastapi errors arrive as {"detail": "..."}, show that text when present
  static String? _detail(String body) {
    try {
      final data = jsonDecode(body);
      if (data is Map && data['detail'] != null) return data['detail'].toString();
    } catch (_) {
      // not json, the caller falls back to its own message
    }
    return null;
  }
}
