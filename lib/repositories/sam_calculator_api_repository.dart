import 'dart:convert';
import 'dart:io';

class SamCalculatorApiRepository {
  final String baseUrl;
  String? authToken;
  final Duration timeout;

  SamCalculatorApiRepository({
    required this.baseUrl,
    this.authToken,
    this.timeout = const Duration(seconds: 20),
  });

  Uri _buildUri(String path) {
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$cleanBase$cleanPath');
  }

  Map<String, String> _headers() => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (authToken != null && authToken!.trim().isNotEmpty)
          'Authorization': 'Bearer ${authToken!.trim()}',
      };

  String? _extractToken(dynamic data) {
    if (data is! Map) return null;
    final map = Map<String, dynamic>.from(data);
    final candidates = [
      map['token'],
      map['accessToken'],
      map['access_token'],
      map['jwt'],
      if (map['data'] is Map) ...[
        (map['data'] as Map)['token'],
        (map['data'] as Map)['accessToken'],
        (map['data'] as Map)['access_token'],
      ],
    ];
    for (final raw in candidates) {
      final cleaned = (raw ?? '').toString().trim();
      if (cleaned.isNotEmpty) return cleaned;
    }
    return null;
  }

  Future<dynamic> _request({
    required String method,
    required String path,
    Object? body,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final uri = _buildUri(path);
      final HttpClientRequest request;

      switch (method.toUpperCase()) {
        case 'GET':
          request = await client.getUrl(uri);
          break;
        case 'POST':
          request = await client.postUrl(uri);
          break;
        default:
          throw UnsupportedError('نوع الطلب غير مدعوم: $method');
      }

      _headers().forEach((k, v) => request.headers.set(k, v));

      if (body != null) {
        final encoded = utf8.encode(jsonEncode(body));
        request.contentLength = encoded.length;
        request.add(encoded);
      }

      final response = await request.close().timeout(timeout);
      final rawBody = await response.transform(utf8.decoder).join();

      if (response.statusCode == 401) {
        final isAuthRoute =
            path == '/api/auth/login' || path == '/api/auth/register';
        if (!isAuthRoute) {
          authToken = null;
          throw HttpException('انتهت صلاحية الجلسة (401).', uri: uri);
        }
        throw HttpException(
          rawBody.trim().isNotEmpty
              ? rawBody
              : 'فشل التحقق من بيانات الحساب (401).',
          uri: uri,
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'فشل الطلب (${response.statusCode}): $rawBody',
          uri: uri,
        );
      }

      if (rawBody.trim().isEmpty) return null;
      return jsonDecode(rawBody);
    } finally {
      client.close(force: true);
    }
  }

  Future<void> login({
    required String phoneOrEmail,
    required String password,
  }) async {
    final data = await _request(
      method: 'POST',
      path: '/api/auth/login',
      body: {
        'phone_or_email': phoneOrEmail.trim(),
        'password': password,
      },
    );
    final token = _extractToken(data);
    if (token != null) authToken = token;
  }

  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final data = await _request(
      method: 'POST',
      path: '/api/auth/register',
      body: {
        'name': name.trim(),
        'phone': phone.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
    final token = _extractToken(data);
    if (token != null) authToken = token;
  }

  Future<List<Map<String, dynamic>>> fetchActiveStores() async {
    final data = await _request(method: 'GET', path: '/api/workspace/bootstrap');
    if (data is! Map) return const [];
    final root = Map<String, dynamic>.from(data);
    final rawStores = (root['stores'] is List)
        ? root['stores'] as List
        : (root['data'] is Map && (root['data'] as Map)['stores'] is List)
            ? (root['data'] as Map)['stores'] as List
            : const [];

    return rawStores
        .where((e) => e is Map)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .where((store) {
          final active = store['is_active'] ?? store['isActive'] ?? true;
          return active == true || active == 1;
        })
        .toList();
  }

  Future<void> sendStudy({
    required String id,
    required String title,
    required String studyType,
    required double estimatedTotal,
    String summaryNotes = '',
  }) async {
    await _request(
      method: 'POST',
      path: '/api/studies',
      body: {
        'id': id,
        'title': title.trim(),
        'study_type': studyType,
        'estimated_total': estimatedTotal,
        'summary_notes': summaryNotes.trim(),
      },
    );
  }

  Future<void> sendOrder({
    required String id,
    required String storeId,
    required String storeName,
    required String requesterName,
    required double totalAmount,
    String? linkedStudyId,
  }) async {
    await _request(
      method: 'POST',
      path: '/api/orders',
      body: {
        'id': id,
        'store_id': storeId,
        'store_name': storeName.trim(),
        'requester_name': requesterName.trim(),
        'total_amount': totalAmount,
        'status': 'pending',
        if (linkedStudyId != null && linkedStudyId.isNotEmpty)
          'linked_study_id': linkedStudyId,
      },
    );
  }
}
