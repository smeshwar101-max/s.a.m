import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_preferences_controller.dart';

class StoreInvoiceScreen extends StatefulWidget {
  final String defaultSummary;
  final double defaultBaseUsd;

  const StoreInvoiceScreen({
    super.key,
    required this.defaultSummary,
    required this.defaultBaseUsd,
  });

  @override
  State<StoreInvoiceScreen> createState() => _StoreInvoiceScreenState();
}

class _StoreInvoiceScreenState extends State<StoreInvoiceScreen> {
  static const Map<String, double> storePriceMultipliers = {
    'متجر سام انرجي (Sam Energy)': 1.00,
    'متجر البكري للطاقة الشمسية': 1.03,
    'متجر الحجاجي للطاقة الشمسية': 0.98,
    'متجر المقبلي للطاقة الشمسية': 1.02,
    'الراعبي للطاقة الشمسية (Al-Raebi For Solar Energy)': 1.04,
    'ملك الطاقة - حمود جرمان وأخوانة (GEN GARMAN)': 1.01,
    'مؤسسة الحمزي التجارية': 0.99,
    'أكتس لأنظمة الطاقة وحلولها (ACTES)': 1.05,
  };

  static List<String> get stores => storePriceMultipliers.keys.toList();

  String _selectedStore = stores.first;
  String _panelBrand = 'تارينا';
  String _batteryBrand = 'ليثيوم';
  String _inverterBrand = 'Deye';
  String _cableBrand = 'بحرة سعودي';
  bool _withInstall = true;
  bool _withGrounding = true;
  final _phoneCtrl = TextEditingController();
  late final TextEditingController _rateCtrl;

  @override
  void initState() {
    super.initState();
    _rateCtrl = TextEditingController(text: samPrefs.exchangeRateYer.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  String _buildInvoiceText({
    required double subUsd,
    required double installUsd,
    required double totalUsd,
    required double rateYer,
  }) {
    final phone = _phoneCtrl.text.trim();
    return [
      'طلب فاتورة منظومة شمسية - $_selectedStore',
      if (phone.isNotEmpty) 'رقم تواصل العميل: $phone',
      if (widget.defaultSummary.isNotEmpty) 'تفاصيل الدراسة: ${widget.defaultSummary}',
      'الماركات: ألواح $_panelBrand | بطارية $_batteryBrand | إنفرتر $_inverterBrand | أسلاك $_cableBrand',
      'سعر الصرف: ${rateYer.toStringAsFixed(0)} ر.ي / \$',
      'التكلفة الأساسية: \$${subUsd.toStringAsFixed(2)} (${formatYer(subUsd * rateYer)})',
      'التركيب: \$${installUsd.toStringAsFixed(2)} (${formatYer(installUsd * rateYer)})',
      'الإجمالي التقديري: \$${totalUsd.toStringAsFixed(2)} (${formatYer(totalUsd * rateYer)})',
    ].join('\n');
  }

  Future<void> _copyInvoice(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ نص الفاتورة بالدولار والريال اليمني إلى الحافظة')),
    );
  }

  Future<void> _sendInvoiceToStore(String text, double totalUsd, double rateYer) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    final phone = _phoneCtrl.text.trim();
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إرسال الفاتورة للمتجر'),
          content: Text(
            'تم تجهيز ونسخ الفاتورة الموجهة إلى ($_selectedStore) بقيمة إجمالية \$${totalUsd.toStringAsFixed(2)} (${formatYer(totalUsd * rateYer)})${phone.isNotEmpty ? ' مع رقم التواصل: $phone' : ''}.\n\nيمكنك الآن لصقها مباشرة في واتساب أو محادثة المتجر لإتمام الطلب.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('تم'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rateYer = max(1.0, double.tryParse(_rateCtrl.text) ?? samPrefs.exchangeRateYer);
    final storeFactor = _StoreInvoiceScreenState.storePriceMultipliers[_selectedStore] ?? 1.0;
    final groundingUsd = _withGrounding ? samPrefs.groundingUsd : 0.0;
    final subUsd = (widget.defaultBaseUsd * storeFactor) + groundingUsd;
    final installUsd = _withInstall ? (subUsd * (samPrefs.installRatePct / 100.0)) : 0.0;
    final totalUsd = subUsd + installUsd;
    final invoiceText = _buildInvoiceText(
      subUsd: subUsd,
      installUsd: installUsd,
      totalUsd: totalUsd,
      rateYer: rateYer,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('متاجر المنظومات والفاتورة')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(value: _selectedStore,
                    decoration: const InputDecoration(labelText: 'اختر المتجر المعتمد'),
                    items: stores.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() => _selectedStore = v ?? stores.first),
                  isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  TextField(controller: _rateCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'سعر الصرف (ريال يمني لكل 1 دولار)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    maxLength: 9,
                    decoration: const InputDecoration(labelText: 'رقم هاتف التواصل (9 أرقام)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  DropdownButtonFormField<String>(value: _panelBrand,
                    decoration: const InputDecoration(labelText: 'ماركة الألواح'),
                    items: const ['تارينا', 'جينكو', 'جي اي']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _panelBrand = v ?? 'تارينا'),
                  isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(value: _batteryBrand,
                    decoration: const InputDecoration(labelText: 'ماركة البطارية'),
                    items: const ['ليثيوم', 'جيل', 'اسيت']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _batteryBrand = v ?? 'ليثيوم'),
                  isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(value: _inverterBrand,
                    decoration: const InputDecoration(labelText: 'ماركة الإنفرتر'),
                    items: const ['Deye', 'Growatt', 'SOFAR', 'Huawei']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _inverterBrand = v ?? 'Deye'),
                  isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(value: _cableBrand,
                    decoration: const InputDecoration(labelText: 'ماركة الأسلاك'),
                    items: const ['بحرة سعودي', 'اسباني', 'ماليزي', 'صيني', 'نوكبا سعودر', 'نوكيا صيني']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _cableBrand = v ?? 'بحرة سعودي'),
                  isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,),
                  SwitchListTile(
                    title: Text('شامل التركيب والتشغيل (+${samPrefs.installRatePct.toStringAsFixed(0)}%)'),
                    value: _withInstall,
                    onChanged: (v) => setState(() => _withInstall = v),
                  ),
                  SwitchListTile(
                    title: const Text('شامل منظومة التأريض (الصواعق)'),
                    value: _withGrounding,
                    onChanged: (v) => setState(() => _withGrounding = v),
                  ),
                ],
              ),
            ),
          ),
          Card(
            color: const Color(0xFFEAF7F0),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المتجر: $_selectedStore',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0D3B46)),
                  ),
                  if (widget.defaultSummary.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('الدراسة: ${widget.defaultSummary}', style: const TextStyle(color: Color(0xFF132A31))),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    'الماركات: ألواح $_panelBrand • بطارية $_batteryBrand • إنفرتر $_inverterBrand • أسلاك $_cableBrand',
                    style: const TextStyle(color: Color(0xFF132A31)),
                  ),
                  const SizedBox(height: 4),
                  Text('سعر الصرف المعتمد: ${rateYer.toStringAsFixed(0)} ر.ي / \$', style: const TextStyle(color: Color(0xFF132A31))),
                  const Divider(),
                  Text(
                    'التكلفة الأساسية: \$${subUsd.toStringAsFixed(2)}  |  ${formatYer(subUsd * rateYer)}',
                    style: const TextStyle(color: Color(0xFF132A31)),
                  ),
                  Text(
                    'التركيب: \$${installUsd.toStringAsFixed(2)}  |  ${formatYer(installUsd * rateYer)}',
                    style: const TextStyle(color: Color(0xFF132A31)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'الإجمالي التقديري: \$${totalUsd.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0D3B46)),
                  ),
                  Text(
                    'بالريال اليمني: ${formatYer(totalUsd * rateYer)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF2E8B57)),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _sendInvoiceToStore(invoiceText, totalUsd, rateYer),
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('إرسال الفاتورة للمتجر'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _copyInvoice(invoiceText),
                      icon: const Icon(Icons.copy_all),
                      label: const Text('نسخ الفاتورة الكاملة'),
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
