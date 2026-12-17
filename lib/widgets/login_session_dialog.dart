import 'package:flutter/material.dart';

class LoginSessionDialog extends StatefulWidget {
  final Map<String, dynamic>? initialSession;
  final ValueChanged<Map<String, dynamic>> onLoggedIn;

  const LoginSessionDialog({
    super.key,
    this.initialSession,
    required this.onLoggedIn,
  });

  @override
  State<LoginSessionDialog> createState() => _LoginSessionDialogState();
}

class _LoginSessionDialogState extends State<LoginSessionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _contactController;
  late final TextEditingController _storeIdController;
  late String _selectedRole;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final init = widget.initialSession ?? const <String, dynamic>{};
    _nameController = TextEditingController(
      text: (init['name'] ?? '').toString(),
    );
    _contactController = TextEditingController(
      text: (init['phoneOrEmail'] ?? '').toString(),
    );
    _storeIdController = TextEditingController(
      text: (init['storeId'] ?? 's_sam_energy').toString(),
    );
    final roleVal = (init['role'] ?? 'user').toString();
    _selectedRole =
        ['user', 'store', 'admin'].contains(roleVal) ? roleVal : 'user';
    _isActive = init['isActive'] is bool ? init['isActive'] as bool : true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _storeIdController.dispose();
    super.dispose();
  }

  List<String> _permissionsForRole(String role) {
    switch (role) {
      case 'admin':
        return const [
          'manage_users',
          'create_store',
          'manage_stores',
          'manage_own_products',
          'manage_products',
          'edit_prices',
          'create_study',
          'submit_order',
          'manage_orders',
        ];
      case 'store':
        return const [
          'manage_own_products',
          'edit_prices',
          'manage_orders',
          'create_study',
          'submit_order',
        ];
      case 'user':
      default:
        return const [
          'create_study',
          'submit_order',
        ];
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final cleanStoreId = _selectedRole == 'store'
        ? (_storeIdController.text.trim().isEmpty
            ? 's_sam_energy'
            : _storeIdController.text.trim())
        : null;

    final session = <String, dynamic>{
      'id': (widget.initialSession?['id'] ??
              'usr_${DateTime.now().millisecondsSinceEpoch}')
          .toString(),
      'name': _nameController.text.trim(),
      'phoneOrEmail': _contactController.text.trim(),
      'role': _selectedRole,
      'isActive': _isActive,
      'permissions': _permissionsForRole(_selectedRole),
      'storeId': cleanStoreId,
    };

    widget.onLoggedIn(session);
    Navigator.of(context).pop(session);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('تسجيل الدخول إلى سام إنرجي'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => (val == null || val.trim().isEmpty)
                      ? 'يرجى إدخال الاسم'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _contactController,
                  decoration: const InputDecoration(
                    labelText: 'رقم الجوال أو البريد الإلكتروني',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'نوع الحساب / الدور',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'user',
                      child: Text('مستخدم (دراسات + فواتير + عرض المتاجر)'),
                    ),
                    DropdownMenuItem(
                      value: 'store',
                      child: Text('تاجر / صاحب متجر (متجره فقط)'),
                    ),
                    DropdownMenuItem(
                      value: 'admin',
                      child: Text('مدير النظام - Admin (كامل الصلاحيات)'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedRole = val);
                  },
                ),
                if (_selectedRole == 'store') ...[
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _storeIdController,
                    decoration: const InputDecoration(
                      labelText: 'معرف المتجر المخصص (Store ID)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (val) => (val == null || val.trim().isEmpty)
                        ? 'يرجى تحديد معرف المتجر للتاجر'
                        : null,
                  ),
                ],
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('الحساب نشط'),
                  value: _isActive,
                  onChanged: (val) => setState(() => _isActive = val),
                ),
              ],
            ),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: _submit,
            child: const Text('دخول'),
          ),
        ],
      ),
    );
  }
}
