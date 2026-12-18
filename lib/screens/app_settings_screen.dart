import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import 'sam_login_screen.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  late bool _darkDraft;
  late String _langDraft;
  late final TextEditingController _rateYerCtrl;

  @override
  void initState() {
    super.initState();
    _darkDraft = samPrefs.isDarkMode;
    _langDraft = samPrefs.lang;
    _rateYerCtrl = TextEditingController(text: samPrefs.exchangeRateYer.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _rateYerCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final exRate = double.tryParse(_rateYerCtrl.text) ?? samPrefs.exchangeRateYer;
    await samPrefs.saveAll(
      darkMode: _darkDraft,
      exchangeRate: exRate,
      language: _langDraft,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          samPrefs.isEnglish ? 'Settings saved successfully' : 'تم حفظ الإعدادات بنجاح',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEn = _langDraft == 'en';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isEn ? 'App Settings' : 'إعدادات التطبيق'),
            Text(
              isEn ? 'SAM Calc • Version v1.0' : 'SAM Calc • النسخة v1.0',
              style: const TextStyle(fontSize: 11.5, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(isEn ? 'Dark Mode' : 'الوضع الليلي (Dark Mode)'),
                    subtitle: Text(
                      isEn
                          ? 'Switch between light and dark theme'
                          : 'تبديل مظهر التطبيق بين النهاري والليلي وحفظه',
                    ),
                    value: _darkDraft,
                    onChanged: (v) async {
                      setState(() => _darkDraft = v);
                      await samPrefs.toggleDarkMode(v);
                    },
                  ),
                  const Divider(),
                  Text(
                    isEn ? 'Language' : 'اللغة / Language',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('العربية')),
                          selected: _langDraft == 'ar',
                          onSelected: (_) async {
                            setState(() => _langDraft = 'ar');
                            await samPrefs.setLanguage('ar');
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('English')),
                          selected: _langDraft == 'en',
                          onSelected: (_) async {
                            setState(() => _langDraft = 'en');
                            await samPrefs.setLanguage('en');
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _rateYerCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: isEn
                          ? 'USD to YER Exchange Rate'
                          : 'سعر صرف الدولار مقابل الريال اليمني (ر.ي / \$)',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saveSettings,
                      icon: const Icon(Icons.save),
                      label: Text(isEn ? 'Save Settings' : 'حفظ الإعدادات'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              title: Text(isEn ? 'Active Account:' : 'الحساب الحالي:'),
              subtitle: Text(samPrefs.greetingName),
              trailing: OutlinedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const SamLoginScreen(navigateToHomeOnSuccess: true)),
                ),
                child: Text(isEn ? 'Login Screen' : 'شاشة الدخول'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
