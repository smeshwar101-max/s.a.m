import 'package:flutter/material.dart';
import 'package:sam_energy/controllers/app_workspace_controller.dart';
import 'package:sam_energy/models/admin_user_model.dart';

class LoginSessionDialog extends StatefulWidget {
  final AppWorkspaceController controller;

  const LoginSessionDialog({
    super.key,
    required this.controller,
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
    final current = widget.controller.currentAdmin;
    _nameController = TextEditingController(
      text: current?.name.isNotEmpty == true ? current!.name : '',
    );
    _contactController = TextEditingController(
      text: current?.phoneOrEmail ?? '',
    );
    _storeIdController = TextEditingController(
      text: current?.storeId ?? 's_sam_energy',
    );
    _selectedRole = current?.role ?? 'user';
    _isActive = current?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _storeIdController.dispose();
    super.dispose();
  }

  List<String> _defaultPermissionsForRole(String role) {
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

  void _submitLogin() {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.controller.currentAdmin;
    final cleanStoreId = _selectedRole == 'store'
        ? (_storeIdController.text.trim().isEmpty
            ? 's_sam_energy'
            : _storeIdController.text.trim())
        : null;

    final loggedInUser = AdminUserModel(
      id: existing?.id ?? 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      phoneOrEmail: _contactController.text.trim(),
      role: _selectedRole,
      isActive: _isActive,
      permissions: _defaultPermissionsForRole(_selectedRole),
      storeId: cleanStoreId,
    );

    widget.controller.setCurrentAdmin(loggedInUser);
    Navigator.of(context).pop(loggedInUser);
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
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: _submitLogin,
            child: const Text('دخول'),
          ),
        ],
      ),
    );
  }
}
