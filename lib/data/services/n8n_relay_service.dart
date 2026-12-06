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

  Future<Map<String, dynamic>> _postJson({
    required String webhookUrl,
    required Map<String, dynamic> payload,
    String relayToken = '',
    Duration timeout = const Duration(seconds: 45),
  }) async {
    final uri = Uri.parse(webhookUrl.trim());
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (relayToken.trim().isNotEmpty) {
      headers['X-Relay-Token'] = relayToken.trim();
    }
    final response = await _client
        .post(uri, headers: headers, body: jsonEncode(payload))
        .timeout(timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('n8n ตอบกลับสถานะ ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic>
        ? decoded
        : <String, dynamic>{'reply': response.body};
  }

  Future<String> rewriteCommand({
    required String webhookUrl,
    required String draft,
    required String model,
    String relayToken = '',
  }) async {
    final decoded = await _postJson(
      webhookUrl: webhookUrl,
      relayToken: relayToken,
      timeout: const Duration(seconds: 30),
      payload: {'mode': 'rewrite', 'message': draft, 'model': model},
    );
    return (decoded['reply'] as String? ?? draft).trim();
  }

  Future<String> analyzeDiff({
    required String webhookUrl,
    required String mode, // 'diff_review' | 'diff_changelog'
    required CommitDiffData diff,
    required String model,
    String relayToken = '',
  }) async {
    final patchSummary = diff.files
        .map((f) => 'File: ${f.filename} (${f.status}, +${f.additions}/-${f.deletions})\n${f.patch}')
        .join('\n\n');
    final prompt =
        'Repo: ${diff.repo}\nCommit: ${diff.shortSha} - ${diff.message}\n\n$patchSummary';
    final decoded = await _postJson(
      webhookUrl: webhookUrl,
      relayToken: relayToken,
      timeout: const Duration(seconds: 50),
      payload: {'mode': mode, 'message': prompt, 'model': model},
    );
    return (decoded['reply'] as String? ?? '').trim();
  }

  Future<GitHubBoardData> fetchGitHubBoard({
    required String webhookUrl,
    String repo = 'Legxcy77/relay',
    String model = 'gemma3:4b',
    String relayToken = '',
  }) async {
    final decoded = await _postJson(
      webhookUrl: webhookUrl,
      relayToken: relayToken,
      timeout: const Duration(seconds: 25),
      payload: {
        'mode': 'github_board',
        'repo': repo,
        'message': 'board',
        'model': model,
      },
    );
    return GitHubBoardData.fromJson(decoded);
  }

  Future<String> commentCommit({
    required String webhookUrl,
    required String repo,
    required String sha,
    required String comment,
    required String model,
    String relayToken = '',
  }) async {
    final decoded = await _postJson(
      webhookUrl: webhookUrl,
      relayToken: relayToken,
      timeout: const Duration(seconds: 30),
      payload: {
        'mode': 'commit_comment',
        'repo': repo,
        'sha': sha,
        'message': comment,
        'model': model,
      },
    );
    return (decoded['reply'] as String? ?? '').trim();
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
