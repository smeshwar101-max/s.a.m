import 'dart:convert';
import 'dart:io';
import 'remote_audit_sender.dart';

class SamRemoteProduct {
  final String id;
  final String storeId;
  final String name;
  final String category;
  final double priceUsd;
  final int stock;

  const SamRemoteProduct({
    required this.id,
    required this.storeId,
    required this.name,
    required this.category,
    required this.priceUsd,
    required this.stock,
  });

  factory SamRemoteProduct.fromJson(Map<String, dynamic> json) {
    return SamRemoteProduct(
      id: (json['id'] ?? '').toString(),
      storeId: (json['store_id'] ?? json['storeId'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? 'عام').toString(),
      priceUsd: double.tryParse((json['price'] ?? 0).toString()) ?? 0.0,
      stock: int.tryParse((json['stock'] ?? 0).toString()) ?? 0,
    );
  }
}

class SamCalculatorApiClient {
  final String baseUrl;
  final String? authToken;
  final Duration timeout;

  const SamCalculatorApiClient({
    required this.baseUrl,
    this.authToken,
    this.timeout = const Duration(seconds: 15),
  });

  Uri _uri(String path) {
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$cleanBase$cleanPath');
  }

  Future<List<SamRemoteProduct>> fetchStoreProducts(String storeId) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await client.getUrl(_uri('/api/stores/$storeId/products'));
      req.headers.set('Accept', 'application/json');
      if (authToken != null && authToken!.isNotEmpty) {
        req.headers.set('Authorization', 'Bearer $authToken');
      }
      final res = await req.close().timeout(timeout);
      final body = await res.transform(utf8.decoder).join();
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw HttpException('فشل جلب منتجات المتجر (${res.statusCode})');
      }
      final decoded = jsonDecode(body);
      final list = decoded is Map<String, dynamic>
          ? (decoded['products'] as List?) ?? const []
          : const [];
      return list
          .whereType>()
          .map(SamRemoteProduct.fromJson)
          .toList();
    } finally {
      client.close(force: true);
    }
  }

  Future<void> submitInvoiceOrder({
    required String orderId,
    required String storeId,
    required String storeName,
    required String requesterName,
    required double totalAmount,
    String? linkedStudyId,
    String? actorEmail,
  }) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final req = await client.postUrl(_uri('/api/orders'));
      req.headers.set('Content-Type', 'application/json');
      req.headers.set('Accept', 'application/json');
      if (authToken != null && authToken!.isNotEmpty) {
        req.headers.set('Authorization', 'Bearer $authToken');
      }
      final payload = utf8.encode(jsonEncode({
        'id': orderId,
        'store_id': storeId,
        'store_name': storeName,
        'requester_name': requesterName,
        if (actorEmail != null && actorEmail.trim().isNotEmpty)
          'requester_email': actorEmail.trim(),
        'linked_study_id': linkedStudyId,
        'total_amount': totalAmount,
        'status': 'pending',
      }));
      req.contentLength = payload.length;
      req.add(payload);
      final res = await req.close().timeout(timeout);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        final errBody = await res.transform(utf8.decoder).join();
        await RemoteAuditSender.sendEvent(
          actionType: 'order_submit_failed',
          summary:
              'فشل إرسال فاتورة ($orderId) للمتجر: $storeName (${res.statusCode})',
          baseUrl: baseUrl,
          bearerToken: authToken,
          actorName: requesterName,
          targetId: orderId,
          success: false,
        );
        throw HttpException('فشل إرسال الفاتورة (${res.statusCode}): $errBody');
      }

      await RemoteAuditSender.sendEvent(
        actionType: 'order_submitted',
        summary:
            'تم إرسال فاتورة ($orderId) للمتجر: $storeName بإجمالي $totalAmount',
        baseUrl: baseUrl,
        bearerToken: authToken,
        actorName: requesterName,
        targetId: orderId,
        success: true,
      );
    } on HttpException {
      rethrow;
    } catch (e) {
      await RemoteAuditSender.sendEvent(
        actionType: 'order_submit_failed',
        summary: 'تعذر إرسال فاتورة ($orderId) للمتجر: $storeName — $e',
        baseUrl: baseUrl,
        bearerToken: authToken,
        actorName: requesterName,
        targetId: orderId,
        success: false,
      );
      rethrow;
    } finally {
      client.close(force: true);
    }
  }
}

