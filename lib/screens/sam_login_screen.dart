import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../repositories/sam_calculator_api_repository.dart';
import 'home_menu_screen.dart';

class SamLoginScreen extends StatefulWidget {
  final ValueChanged>? onAuthSuccess;
  final bool navigateToHomeOnSuccess;
  final SamCalculatorApiRepository? apiRepository;

  const SamLoginScreen({
    super.key,
    this.onAuthSuccess,
    this.navigateToHomeOnSuccess = true,
    this.apiRepository,
  });

  @override
  State<SamLoginScreen> createState() => _SamLoginScreenState();
}

class _SamLoginScreenState extends State<SamLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late final SamCalculatorApiRepository _api;

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  static const Color _darkTeal = Color(0xFF0E4D54);
  static const Color _solarGold = Color(0xFFD4A017);
  static const Color _solarGreen = Color(0xFF1E7E34);
  static const Color _softBg = Color(0xFFF1F4F5);

  @override
  void initState() {
    super.initState();
    _api = widget.apiRepository ??
        SamCalculatorApiRepository(baseUrl: 'https://admin-sam.onrender.com');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showNotice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _completeAuth(Map<String, dynamic> session) async {
    await samPrefs.setLoggedInSession(
      name: (session['name'] ?? '').toString(),
      email: (session['email'] ?? '').toString(),
      isGuest: session['isGuest'] == true,
    );
    widget.onAuthSuccess?.call(session);
    if (!mounted) return;
    if (widget.navigateToHomeOnSuccess) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SamHomeMenuScreen()),
      );
    }
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      await _api.login(phoneOrEmail: email, password: password);
      if (_api.authToken == null || _api.authToken!.trim().isEmpty) {
        throw StateError('لم يرجع الخادم رمز جلسة صالح.');
      }

      final derivedName = email.contains('@') ? email.split('@').first : email;
      await _completeAuth({
        'mode': 'user',
        'role': 'user',
        'isGuest': false,
        'email': email,
        'name': derivedName,
        'token': _api.authToken,
      });
    } catch (e) {
      _showNotice('تعذر تسجيل الدخول: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleGuestEntry() async {
    _api.authToken = null;
    await _completeAuth({
      'mode': 'guest',
      'role': 'guest',
      'isGuest': true,
      'email': '',
      'name': 'زائر',
    });
  }

  void _handleRegister() {
    final emailCtrl = TextEditingController(text: _emailController.text.trim());
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('انشاء حساب جديد - SAM Calc'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم الهاتف',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'كلمة السر',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _showNotice(
                  'إنشاء الحساب الجديد يتم عبر الإدارة أو تفعيل مسار التسجيل في الخادم.',
                );
              },
              child: const Text('إغلاق'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleForgotPassword() {
    final emailText = _emailController.text.trim();
    _showNotice(
      emailText.isEmpty
          ? 'يرجى إدخال البريد الإلكتروني أولاً لاستعادة كلمة السر.'
          : 'تواصل مع الإدارة لاستعادة كلمة السر للحساب $emailText',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outerBg = isDark ? const Color(0xFF0B161B) : _softBg;
    final cardBg = isDark ? const Color(0xFF132229) : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF1F2937);
    final mutedColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: outerBg,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/sam_energy_logo.png',
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'SAM Calc',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: titleColor),
                        decoration: InputDecoration(
                          hintText: 'البريد الإلكتروني',
                          hintStyle: TextStyle(color: mutedColor),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'يرجى إدخال البريد الإلكتروني'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            child: Container(
                              width: 48,
                              height: 50,
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _darkTeal,
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: titleColor,
                                size: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textAlign: TextAlign.right,
                              style: TextStyle(color: titleColor),
                              decoration: InputDecoration(
                                hintText: 'كلمة السر',
                                hintStyle: TextStyle(color: mutedColor),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                      ? 'يرجى إدخال كلمة السر'
                                      : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: _handleForgotPassword,
                          child: Text(
                            'نسيت كلمة السر ؟',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _handleSignIn,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _darkTeal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: _solarGold,
                                width: 1.4,
                              ),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'تسجيل الدخول',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _handleGuestEntry,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _solarGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'دخول ك زائر',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: _handleRegister,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: cardBg,
                            foregroundColor: titleColor,
                            side: const BorderSide(
                              color: _darkTeal,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'انشاء حساب',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'لا املك حساب',
                               
import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../repositories/sam_calculator_api_repository.dart';
import 'home_menu_screen.dart';

class SamLoginScreen extends StatefulWidget {
  final ValueChanged>? onAuthSuccess;
  final bool navigateToHomeOnSuccess;
  final SamCalculatorApiRepository? apiRepository;

  const SamLoginScreen({
    super.key,
    this.onAuthSuccess,
    this.navigateToHomeOnSuccess = true,
    this.apiRepository,
  });

  @override
  State<SamLoginScreen> createState() => _SamLoginScreenState();
}

class _SamLoginScreenState extends State<SamLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late final SamCalculatorApiRepository _api;

  bool _obscurePassword = true;
  bool _isSubmitting = false;

  static const Color _darkTeal = Color(0xFF0E4D54);
  static const Color _solarGold = Color(0xFFD4A017);
  static const Color _solarGreen = Color(0xFF1E7E34);
  static const Color _softBg = Color(0xFFF1F4F5);

  @override
  void initState() {
    super.initState();
    _api = widget.apiRepository ??
        SamCalculatorApiRepository(baseUrl: 'https://admin-sam.onrender.com');
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showNotice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _completeAuth(Map<String, dynamic> session) async {
    await samPrefs.setLoggedInSession(
      name: (session['name'] ?? '').toString(),
      email: (session['email'] ?? '').toString(),
      isGuest: session['isGuest'] == true,
    );
    widget.onAuthSuccess?.call(session);
    if (!mounted) return;
    if (widget.navigateToHomeOnSuccess) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const SamHomeMenuScreen()),
      );
    }
  }

  Future<void> _handleSignIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      await _api.login(phoneOrEmail: email, password: password);
      if (_api.authToken == null || _api.authToken!.trim().isEmpty) {
        throw StateError('لم يرجع الخادم رمز جلسة صالح.');
      }

      final derivedName = email.contains('@') ? email.split('@').first : email;
      await _completeAuth({
        'mode': 'user',
        'role': 'user',
        'isGuest': false,
        'email': email,
        'name': derivedName,
        'token': _api.authToken,
      });
    } catch (e) {
      _showNotice('تعذر تسجيل الدخول: $e');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleGuestEntry() async {
    _api.authToken = null;
    await _completeAuth({
      'mode': 'guest',
      'role': 'guest',
      'isGuest': true,
      'email': '',
      'name': 'زائر',
    });
  }

  void _handleRegister() {
    final emailCtrl = TextEditingController(text: _emailController.text.trim());
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('انشاء حساب جديد - SAM Calc'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'رقم الهاتف',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'البريد الإلكتروني',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'كلمة السر',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _showNotice(
                  'إنشاء الحساب الجديد يتم عبر الإدارة أو تفعيل مسار التسجيل في الخادم.',
                );
              },
              child: const Text('إغلاق'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleForgotPassword() {
    final emailText = _emailController.text.trim();
    _showNotice(
      emailText.isEmpty
          ? 'يرجى إدخال البريد الإلكتروني أولاً لاستعادة كلمة السر.'
          : 'تواصل مع الإدارة لاستعادة كلمة السر للحساب $emailText',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outerBg = isDark ? const Color(0xFF0B161B) : _softBg;
    final cardBg = isDark ? const Color(0xFF132229) : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF1F2937);
    final mutedColor =
        isDark ? const Color(0xFF9CA3AF) : const Color(0xFF4B5563);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: outerBg,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/sam_energy_logo.png',
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'SAM Calc',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: _emailController,
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        keyboardType: TextInputType.emailAddress,
                        style: TextStyle(color: titleColor),
                        decoration: InputDecoration(
                          hintText: 'البريد الإلكتروني',
                          hintStyle: TextStyle(color: mutedColor),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (val) => (val == null || val.trim().isEmpty)
                            ? 'يرجى إدخال البريد الإلكتروني'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            child: Container(
                              width: 48,
                              height: 50,
                              decoration: BoxDecoration(
                                color: cardBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _darkTeal,
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: titleColor,
                                size: 22,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              textAlign: TextAlign.right,
                              style: TextStyle(color: titleColor),
                              decoration: InputDecoration(
                                hintText: 'كلمة السر',
                                hintStyle: TextStyle(color: mutedColor),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                      ? 'يرجى إدخال كلمة السر'
                                      : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: _handleForgotPassword,
                          child: Text(
                            'نسيت كلمة السر ؟',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : _handleSignIn,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _darkTeal,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: const BorderSide(
                                color: _solarGold,
                                width: 1.4,
                              ),
                            ),
                          ),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  'تسجيل الدخول',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _handleGuestEntry,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _solarGreen,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'دخول ك زائر',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: _handleRegister,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: cardBg,
                            foregroundColor: titleColor,
                            side: const BorderSide(
                              color: _darkTeal,
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'انشاء حساب',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'لا املك حساب',
                               

