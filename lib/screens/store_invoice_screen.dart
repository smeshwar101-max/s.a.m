import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_preferences_controller.dart';

class _StoreInfo {
  final String name;
  final String iconEmoji;
  final Color tintBg;
  final double multiplier;

  const _StoreInfo({
    required this.name,
    required this.iconEmoji,
    required this.tintBg,
    required this.multiplier,
  });
}

class _CartItem {
  final String title;
  final String brand;
  final double unitUsd;
  int qty;

  _CartItem({
    required this.title,
    required this.brand,
    required this.unitUsd,
    this.qty = 1,
  });
}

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
  static const Color _darkTeal = Color(0xFF0E4D54);
  static const Color _solarGreen = Color(0xFF2E8B57);
  static const Color _softBg = Color(0xFFF1F4F5);

  static const List<_StoreInfo> _stores = [
    _StoreInfo(
      name: 'متجر سام انرجي (Sam Energy)',
      iconEmoji: '☀️',
      tintBg: Color(0xFFEAF7F0),
      multiplier: 1.00,
    ),
    _StoreInfo(
      name: 'متجر البكري للطاقة الشمسية',
      iconEmoji: '🔆',
      tintBg: Color(0xFFFFF8E6),
      multiplier: 1.03,
    ),
    _StoreInfo(
      name: 'متجر الحجاجي للطاقة الشمسية',
      iconEmoji: '⚡',
      tintBg: Color(0xFFEBF5FF),
      multiplier: 0.98,
    ),
    _StoreInfo(
      name: 'متجر المقبلي للطاقة الشمسية',
      iconEmoji: '🔋',
      tintBg: Color(0xFFE8F6EF),
      multiplier: 1.02,
    ),
    _StoreInfo(
      name: 'الراعبي للطاقة الشمسية (Al-Raebi For Solar Energy)',
      iconEmoji: '🌞',
      tintBg: Color(0xFFFFF3E0),
      multiplier: 1.04,
    ),
    _StoreInfo(
      name: 'ملك الطاقة - حمود جرمان وأخوانة (GEN GARMAN)',
      iconEmoji: '👑',
      tintBg: Color(0xFFF3E8FF),
      multiplier: 1.01,
    ),
    _StoreInfo(
      name: 'مؤسسة الحمزي التجارية',
      iconEmoji: '🏬',
      tintBg: Color(0xFFE0F2FE),
      multiplier: 0.99,
    ),
    _StoreInfo(
      name: 'أكتس لأنظمة الطاقة وحلولها (ACTES)',
      iconEmoji: '🛠️',
      tintBg: Color(0xFFF1F5F9),
      multiplier: 1.05,
    ),
  ];

  _StoreInfo _selectedStore = _stores.first;
  String _panelBrand = 'تارينا';
  String _batteryBrand = 'ليثيوم';
  String _inverterBrand = 'Deye';
  String _cableBrand = 'بحرة سعودي';
  bool _withInstall = true;
  bool _withGrounding = true;

  final List<_CartItem> _cart = [];
  final TextEditingController _phoneCtrl = TextEditingController();
  late final TextEditingController _rateCtrl;

  @override
  void initState() {
    super.initState();
    _rateCtrl =
        TextEditingController(text: samPrefs.exchangeRateYer.toStringAsFixed(0));
    if (widget.defaultBaseUsd > 0) {
      _cart.add(_CartItem(
        title: widget.defaultSummary.isNotEmpty
            ? widget.defaultSummary
            : 'منظومة شمسية مخصصة',
        brand: 'حسب الدراسة',
        unitUsd: widget.defaultBaseUsd,
        qty: 1,
      ));
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  double get _rateYer =>
      max(1.0, double.tryParse(_rateCtrl.text) ?? samPrefs.exchangeRateYer);

  double get _cartBaseUsd =>
      _cart.fold(0.0, (sum, item) => sum + (item.unitUsd * item.qty));

  double get _subUsd {
    final base = _cart.isNotEmpty ? _cartBaseUsd : widget.defaultBaseUsd;
    final groundingUsd = _withGrounding ? samPrefs.groundingUsd : 0.0;
    return (base * _selectedStore.multiplier) + groundingUsd;
  }

  double get _installUsd =>
      _withInstall ? (_subUsd * (samPrefs.installRatePct / 100.0)) : 0.0;

  double get _totalUsd => _subUsd + _installUsd;

  String _buildInvoiceText() {
    final phone = _phoneCtrl.text.trim();
    return [
      'طلب فاتورة منظومة شمسية - ${_selectedStore.name}',
      if (phone.isNotEmpty) 'رقم تواصل العميل: $phone',
      if (widget.defaultSummary.isNotEmpty)
        'تفاصيل الدراسة: ${widget.defaultSummary}',
      if (_cart.isNotEmpty)
        'العناصر: ${_cart.map((e) => "${e.title} (×${e.qty})").join("، ")}',
      'الماركات: ألواح $_panelBrand | بطارية $_batteryBrand | إنفرتر $_inverterBrand | أسلاك $_cableBrand',
      'سعر الصرف: ${_rateYer.toStringAsFixed(0)} ر.ي / \$',
      'التكلفة الأساسية: \$${_subUsd.toStringAsFixed(2)} (${formatYer(_subUsd * _rateYer, lang: samPrefs.lang)})',
      'التركيب: \$${_installUsd.toStringAsFixed(2)} (${formatYer(_installUsd * _rateYer, lang: samPrefs.lang)})',
      'الإجمالي التقديري: \$${_totalUsd.toStringAsFixed(2)} (${formatYer(_totalUsd * _rateYer, lang: samPrefs.lang)})',
    ].join('\n');
  }

  void _openCartSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final invoiceText = _buildInvoiceText();
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'سلة المشتريات والفاتورة',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: _darkTeal,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    Text(
                      'المتجر المختار: ${_selectedStore.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _solarGreen,
                      ),
                    ),
                    const Divider(height: 20),
                    if (_cart.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('السلة فارغة حالياً. يمكنك إضافة عناصر أو إرسال الدراسة الحالية.'),
                      )
                    else
                      ..._cart.map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item.title,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            '${item.brand} • \$${item.unitUsd.toStringAsFixed(0)} × ${item.qty}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () {
                              setState(() => _cart.remove(item));
                              setSheetState(() {});
                            },
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _rateCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) {
                        setState(() {});
                        setSheetState(() {});
                      },
                      decoration: const InputDecoration(
                        labelText: 'سعر الصرف (ريال يمني / دولار)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      maxLength: 9,
                      decoration: const InputDecoration(
                        labelText: 'رقم هاتف التواصل (9 أرقام)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'شامل التركيب والتشغيل (+${samPrefs.installRatePct.toStringAsFixed(0)}%)',
                      ),
                      value: _withInstall,
                      onChanged: (v) {
                        setState(() => _withInstall = v);
                        setSheetState(() {});
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('شامل منظومة التأريض (الصواعق)'),
                      value: _withGrounding,
                      onChanged: (v) {
                        setState(() => _withGrounding = v);
                        setSheetState(() {});
                      },
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF7F0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الإجمالي: \$${_totalUsd.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _darkTeal,
                            ),
                          ),
                          Text(
                            formatYer(_totalUsd * _rateYer, lang: samPrefs.lang),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _solarGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: _solarGreen,
                            ),
                            onPressed: () async {
                              await Clipboard.setData(
                                  ClipboardData(text: invoiceText));
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'تم نسخ وتجهيز الفاتورة لـ ${_selectedStore.name}',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.send_rounded),
                            label: const Text('إرسال الفاتورة'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                                ClipboardData(text: invoiceText));
                            if (!ctx.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('تم نسخ نص الفاتورة'),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_all),
                          label: const Text('نسخ'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0B161B) : _softBg;
    final cardBg = isDark ? const Color(0xFF132229) : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: _darkTeal,
          foregroundColor: Colors.white,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'متاجر المنظومات والفاتورة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'SAM Calc',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(2),
                  child: Image.asset(
                    'assets/images/sam_energy_logo.png',
                    width: 36,
                    height: 36,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            // 1) Cart Summary Card (matching the web UI)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سلة المشتريات: ${_cart.length} عنصر',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${_totalUsd.toStringAsFixed(2)} • ${formatYer(_totalUsd * _rateYer, lang: samPrefs.lang)}',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _solarGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _openCartSheet,
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: Text(
                        'عرض السلة والفاتورة (${_cart.length})',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2) Stores Grid Card (matching the web UI)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المتاجر المعتمدة (اضغط على أيقونة المتجر)',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.96,
                    ),
                    itemCount: _stores.length,
                    itemBuilder: (context, index) {
                      final store = _stores[index];
                      final isSelected = store.name == _selectedStore.name;
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          setState(() => _selectedStore = store);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFEAF7F0)
                                : cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? _solarGreen
                                  : const Color(0xFFE5E7EB),
                              width: isSelected ? 1.8 : 1.0,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: store.tintBg,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  store.iconEmoji,
                                  style: const TextStyle(fontSize: 28),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                store.name,
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? _darkTeal
                                      : titleColor,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3) Quick Brand Selection
            Card(
              color: cardBg,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'خيارات الماركات السريعة للمتجر المختار',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _panelBrand,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'ماركة الألواح',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const ['تارينا', 'جينكو', 'جي اي']
                          .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _panelBrand = v ?? 'تارينا'),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _batteryBrand,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'ماركة البطارية',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const ['ليثيوم', 'جيل', 'اسيت']
                          .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _batteryBrand = v ?? 'ليثيوم'),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _inverterBrand,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'ماركة الإنفرتر',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const ['Deye', 'Growatt', 'SOFAR', 'Huawei']
                          .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _inverterBrand = v ?? 'Deye'),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _cableBrand,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'ماركة الأسلاك',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: const [
                        'بحرة سعودي',
                        'اسباني',
                        'ماليزي',
                        'صيني',
                        'نوكبا سعودر',
                        'نوكيا صيني'
                      ]
                          .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _cableBrand = v ?? 'بحرة سعودي'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
