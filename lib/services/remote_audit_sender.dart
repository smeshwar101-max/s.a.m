import 'dart:convert';
import 'package:http/http.dart' as http;

class RemoteAuditSender {
  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://admin-sam.onrender.com',
  );

  static Future<bool> sendEvent({
    required String actionType,
    required String summary,
    String baseUrl = defaultBaseUrl,
    String? bearerToken,
    String actorId = 'unknown',
    String actorName = 'مستخدم الحاسبة',
    String actorRole = 'user',
    String? targetId,
    bool success = true,
  }) async {
    final cleanBase = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleanBase.isEmpty || summary.trim().isEmpty) return false;

    final uri = Uri.parse('$cleanBase/api/audit-logs');
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (bearerToken != null && bearerToken.trim().isNotEmpty)
        'Authorization': 'Bearer ${bearerToken.trim()}',
    };

    final payload = <String, dynamic>{
      'app_name': 'sam_calculator',
      'actor_id': actorId,
      'actor_name': actorName,
      'actor_role': actorRole,
      'action_type': actionType,
      'summary': summary.trim(),
      'target_id': targetId,
      'success': success,
    };

    try {
      final resp = await http
          .post(uri, headers: headers, body: jsonEncode(payload))
          .timeout(const Duration(seconds: 15));
      return resp.statusCode >= 200 && resp.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
