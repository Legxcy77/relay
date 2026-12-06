import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/models/relay_models.dart';

class N8nRelayResult {
  final String reply;
  final String? action;
  final CommitDiffData? diffData;

  const N8nRelayResult({
    required this.reply,
    this.action,
    this.diffData,
  });
}

class N8nRelayService {
  N8nRelayService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<N8nRelayResult> sendCommand({
    required String webhookUrl,
    required String message,
    required String model,
    required String channelId,
    String relayToken = '',
    List<Map<String, String>> history = const [],
  }) async {
    final uri = Uri.parse(webhookUrl.trim());
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (relayToken.trim().isNotEmpty) {
      headers['X-Relay-Token'] = relayToken.trim();
    }
    final response = await _client
        .post(
          uri,
          headers: headers,
          body: jsonEncode({
            'message': message,
            'model': model,
            'channelId': channelId,
            'history': history,
          }),
        )
        .timeout(const Duration(seconds: 60));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('n8n ตอบกลับสถานะ ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      final rawDiff = decoded['diffData'];
      return N8nRelayResult(
        reply: (decoded['reply'] as String?) ?? response.body,
        action: decoded['action'] as String?,
        diffData: rawDiff is Map
            ? CommitDiffData.fromJson(Map<String, dynamic>.from(rawDiff))
            : null,
      );
    }
    return N8nRelayResult(reply: response.body);
  }

  Future<String> rewriteCommand({
    required String webhookUrl,
    required String draft,
    required String model,
    String relayToken = '',
  }) async {
    final uri = Uri.parse(webhookUrl.trim());
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (relayToken.trim().isNotEmpty) {
      headers['X-Relay-Token'] = relayToken.trim();
    }
    final response = await _client
        .post(
          uri,
          headers: headers,
          body: jsonEncode({
            'mode': 'rewrite',
            'message': draft,
            'model': model,
          }),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('n8n ตอบกลับสถานะ ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic> && decoded['reply'] is String) {
      return (decoded['reply'] as String).trim();
    }
    return draft;
  }

  Future<bool> pingWebhookBase(String webhookUrl) async {
    try {
      final parsed = Uri.parse(webhookUrl.trim());
      final healthUri = parsed.replace(path: '/healthz', query: null);
      final resp =
          await _client.get(healthUri).timeout(const Duration(seconds: 4));
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
