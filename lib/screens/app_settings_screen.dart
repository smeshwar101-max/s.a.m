import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  late bool _darkDraft;
  late final TextEditingController _rateYerCtrl;
  late final TextEditingController _ownerInfoCtrl;

  @override
  void initState() {
    super.initState();
    _darkDraft = samPrefs.isDarkMode;
    _rateYerCtrl = TextEditingController(text: samPrefs.exchangeRateYer.toStringAsFixed(0));
    _ownerInfoCtrl = TextEditingController(text: samPrefs.ownerInfo);
  }

  @override
  void dispose() {
    _rateYerCtrl.dispose();
    _ownerInfoCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final exRate = double.tryParse(_rateYerCtrl.text) ?? samPrefs.exchangeRateYer;
    await samPrefs.saveAll(
      darkMode: _darkDraft,
      exchangeRate: exRate,
      ownerDetails: _ownerInfoCtrl.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الإعدادات ومعلومات صاحب الحساب محلياً بنجاح')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إعدادات التطبيق')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('الوضع الليلي (Dark Mode)'),
                    subtitle: const Text('تبديل مظهر التطبيق بين النهاري والليلي وحفظه'),
                    value: _darkDraft,
                    onChanged: (v) async {
                      setState(() => _darkDraft = v);
                      await samPrefs.toggleDarkMode(v);
                    },
                  ),
                  const Divider(),
                  TextField(controller: _rateYerCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'سعر صرف الدولار مقابل الريال اليمني (ر.ي / \$)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 12),
                  TextField(controller: _ownerInfoCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'معلومات صاحب الحساب',
                      hintText: 'الاسم، رقم الهاتف، العنوان أو الفرع...',
                    ),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saveSettings,
                      icon: const Icon(Icons.save),
                      label: const Text('حفظ الإعدادات'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
