import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'widgets/login_session_dialog.dart';

const String kSamApiBaseUrl = String.fromEnvironment(
  'SAM_API_BASE_URL',
  defaultValue: '',
);
const String kSamApiAuthToken = String.fromEnvironment(
  'SAM_API_AUTH_TOKEN',
  defaultValue: '',
);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SamEnergyWorkspaceApp());
}

class SamEnergyWorkspaceApp extends StatefulWidget {
  const SamEnergyWorkspaceApp({super.key});

  @override
  State<SamEnergyWorkspaceApp> createState() => _SamEnergyWorkspaceAppState();
}

class _SamEnergyWorkspaceAppState extends State<SamEnergyWorkspaceApp> {
  Map<String, dynamic>? _session;
  bool _dialogShown = false;
  String? _apiStatus;
  bool _loadingApi = false;

  final List<Map<String, dynamic>> _stores = [
    {
      'id': 's_sam_energy',
      'name': 'متجر سام إنرجي الرئيسي',
      'city': 'صنعاء',
      'isActive': true,
    },
    {
      'id': 's_taiz_branch',
      'name': 'فرع تعز للطاقة الشمسية',
      'city': 'تعز',
      'isActive': true,
    },
  ];

  final List<Map<String, dynamic>> _studies = [];
  final List<Map<String, dynamic>> _orders = [];

  Future<void> _testApiConnection(Map<String, dynamic> session) async {
    final baseUrl = kSamApiBaseUrl.trim();
    if (baseUrl.isEmpty) {
      setState(() {
        _apiStatus =
            'الوضع الحالي: محلي (SQLite / Local) — لم يتم تمرير SAM_API_BASE_URL';
      });
      return;
    }

    setState(() {
      _loadingApi = true;
      _apiStatus = 'جاري الاتصال بالخادم: $baseUrl ...';
    });

    try {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 8);
      final uri = Uri.parse('$baseUrl/api/workspace/bootstrap');
      final req = await client.getUrl(uri);
      req.headers.set('x-user-role', (session['role'] ?? 'user').toString());
      req.headers.set('x-user-id', (session['id'] ?? '').toString());
      if (session['storeId'] != null) {
        req.headers.set('x-store-id', session['storeId'].toString());
      }
      if (kSamApiAuthToken.trim().isNotEmpty) {
        req.headers.set('Authorization', 'Bearer ${kSamApiAuthToken.trim()}');
      }
      final resp = await req.close();
      final body = await resp.transform(utf8.decoder).join();
      client.close();

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        setState(() {
          _loadingApi = false;
          _apiStatus = 'متصل بالخادم بنجاح (${resp.statusCode})';
        });
      } else {
        setState(() {
          _loadingApi = false;
          _apiStatus = 'استجابة الخادم (${resp.statusCode}): $body';
        });
      }
    } catch (e) {
      setState(() {
        _loadingApi = false;
        _apiStatus = 'تعذر الوصول إلى الخادم: $e';
      });
    }
  }

  void _openLoginDialog(BuildContext ctx) {
    showDialog<Map<String, dynamic>>(
      context: ctx,
      barrierDismissible: false,
      builder: (_) => LoginSessionDialog(
        initialSession: _session,
        onLoggedIn: (newSession) {
          setState(() {
            _session = newSession;
          });
          _testApiConnection(newSession);
        },
      ),
    );
  }

  List<Map<String, dynamic>> get _visibleStores {
    final sess = _session;
    if (sess == null) return const [];
    final role = (sess['role'] ?? 'user').toString();
    if (role == 'admin' || role == 'user') {
      return _stores;
    }
    final assignedStoreId = (sess['storeId'] ?? 's_sam_energy').toString();
    return _stores.where((s) => s['id'] == assignedStoreId).toList();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سام إنرجي - Sam Energy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B5E20),
        useMaterial3: true,
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Builder(
          builder: (innerCtx) {
            if (!_dialogShown && _session == null) {
              _dialogShown = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _openLoginDialog(innerCtx);
              });
            }

            final role = (_session?['role'] ?? 'غير مسجل').toString();
            final name =
                (_session?['name'] ?? 'بانتظار تسجيل الدخول').toString();
            final storeId = _session?['storeId']?.toString();
            final apiLine = _apiStatus ?? '';

            return Scaffold(
              appBar: AppBar(
                title: const Text('منصة إدارة سام - Sam Energy'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.switch_account),
                    tooltip: 'تبديل الحساب / تسجيل الدخول',
                    onPressed: () => _openLoginDialog(innerCtx),
                  ),
                ],
              ),
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.verified_user),
                      title: Text('المستخدم: $name'),
                      subtitle: Text(
                        'الدور: $role${storeId != null ? ' • المتجر: $storeId' : ''}\n$apiLine',
                      ),
                      trailing: _loadingApi
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : TextButton(
                              onPressed: () => _openLoginDialog(innerCtx),
                              child: const Text('تغيير الدور'),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'المتاجر المتاحة حسب الدور:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  ..._visibleStores.map(
                    (s) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.storefront),
                        title: Text(s['name'].toString()),
                        subtitle:
                            Text('الفرع: ${s['city']} • المعرف: ${s['id']}'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _session == null
                        ? null
                        : () {
                            setState(() {
                              _studies.add({
                                'title': 'دراسة منظومة #${_studies.length + 1}',
                                'by': name,
                              });
                            });
                          },
                    icon: const Icon(Icons.calculate),
                    label: Text('إضافة دراسة جديدة (${_studies.length})'),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _session == null
                        ? null
                        : () {
                            final targetStore = _visibleStores.isNotEmpty
                                ? _visibleStores.first['name'].toString()
                                : 'متجر سام إنرجي الرئيسي';
                            setState(() {
                              _orders.add({
                                'id': 'INV-${_orders.length + 101}',
                                'store': targetStore,
                                'by': name,
                              });
                            });
                          },
                    icon: const Icon(Icons.receipt_long),
                    label: Text('إرسال فاتورة جديدة (${_orders.length})'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
