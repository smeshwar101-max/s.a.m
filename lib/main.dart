import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() => runApp(const SamEnergyApp());

class SamEnergyApp extends StatelessWidget {
  const SamEnergyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حاسبه المنظومة الشمسية سام انرجي • Sam Energy V8.54 Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0D3B46),
          primary: const Color(0xFF0D3B46),
          secondary: const Color(0xFF2E8B57),
        ),
        scaffoldBackgroundColor: const Color(0xFFEEF3F5),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const SamAuthGateScreen(),
    );
  }
}

class SavedStudyRecord {
  final String id, type, title, details, dateStr;
  SavedStudyRecord({
    required this.id,
    required this.type,
    required this.title,
    required this.details,
    required this.dateStr,
  });
}

class InvoiceLineItem {
  final String name;
  final int qty;
  final double unitPrice;
  InvoiceLineItem({
    required this.name,
    required this.qty,
    required this.unitPrice,
  });
  double get total => qty * unitPrice;
}

class StoreInfo {
  final String name;
  final String city;
  final String icon;
  final Color accentColor;
  final double multiplier;
  const StoreInfo({
    required this.name,
    required this.city,
    required this.icon,
    required this.accentColor,
    required this.multiplier,
  });
}

class SamAppState {
  static final SamAppState instance = SamAppState._internal();
  SamAppState._internal();

  final List<SavedStudyRecord> studies = [];
  final List<InvoiceLineItem> invoiceItems = [];

  String lastClientPhone = '';
  String lastStoreName = 'متجر سام انرجي (Sam Energy)';
  bool lastWithInstall = true;
  bool lastWithGrounding = true;
  String lastStudyKind = 'home';
  String lastCableMetal = 'copper';
  String lastStudySummary = '';
  String lastNote = '';

  int calcPanelsCount = 4;
  int calcPanelWatts = 585;
  int calcInverterKva = 5;
  int calcBatteriesCount = 1;
  double calcBatteryKwhEach = 5.12;
  double calcPumpKw = 11.0;
  int calcImpellers = 7;
  int calcCableMeters = 40;
  int calcCableMm2 = 10;

  String selectedPanelBrand = 'تارينا';
  String selectedBatteryBrand = 'ليثيوم';
  String selectedInverterBrand = 'Deye';
  String selectedPumpBrand = 'تركي';
  String selectedImpellerBrand = 'تركي';
  String selectedCableBrand = 'اسباني';

  bool isGuest = true;
  String activeAccount = 'guest';
  String activeRole = 'user';

  static const List<StoreInfo> stores = [
    StoreInfo(name: 'متجر سام انرجي (Sam Energy)', city: 'صنعاء — المعتمد الرئيسي', icon: '☀️', accentColor: Color(0xFF0D3B46), multiplier: 1.00),
    StoreInfo(name: 'متجر البكري للطاقة الشمسية', city: 'صنعاء — شارع الستين', icon: '🔆', accentColor: Color(0xFF1D4ED8), multiplier: 1.03),
    StoreInfo(name: 'متجر الحجاجي للطاقة الشمسية', city: 'صنعاء — التحرير', icon: '⚡', accentColor: Color(0xFF047857), multiplier: 0.98),
    StoreInfo(name: 'متجر المقبلي للطاقة الشمسية', city: 'صنعاء — مذبح', icon: '🔋', accentColor: Color(0xFFB45309), multiplier: 1.02),
    StoreInfo(name: 'الراعبي للطاقة الشمسية (Al-Raebi For Solar Energy)', city: 'صنعاء — حدة', icon: '🌞', accentColor: Color(0xFF0F766E), multiplier: 1.04),
    StoreInfo(name: 'ملك الطاقة - حمود جرمان وأخوانة (GEN GARMAN)', city: 'صنعاء — شميلة', icon: '👑', accentColor: Color(0xFF7C2D12), multiplier: 1.01),
    StoreInfo(name: 'مؤسسة الحمزي التجارية', city: 'صنعاء — الحصبة', icon: '🏢', accentColor: Color(0xFF4338CA), multiplier: 0.99),
    StoreInfo(name: 'أكتس لأنظمة الطاقة وحلولها (ACTES)', city: 'صنعاء — السبعين', icon: '🛠️', accentColor: Color(0xFF15803D), multiplier: 1.05),
  ];

  static double multiplierFor(String storeName) {
    for (final s in stores) {
      if (s.name == storeName) return s.multiplier;
    }
    return 1.00;
  }

  void addStudy(String type, String title, String details) {
    final now = DateTime.now();
    final dStr =
        '${now.year}/${now.month.toString().padLeft(2, '0')}/${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    studies.insert(
      0,
      SavedStudyRecord(
        id: now.microsecondsSinceEpoch.toString(),
        type: type,
        title: title,
        details: details,
        dateStr: dStr,
      ),
    );
  }

  void buildInvoiceForCurrentStudy() {
    final mult = multiplierFor(lastStoreName);
    invoiceItems.clear();
    final double panelUnit = ((calcPanelWatts * 0.148) * mult * 100).round() / 100;
    final double cableUnit = ((1.8 + calcCableMm2 * 0.35) * mult * 100).round() / 100;

    if (lastStudyKind == 'pump') {
      final double pumpUnit = ((calcPumpKw * 235.0) * mult * 100).round() / 100;
      final double impUnit = ((calcImpellers * 65.0) * mult * 100).round() / 100;
      invoiceItems.addAll([
        InvoiceLineItem(name: 'ألواح شمسية (${calcPanelWatts}W) — $selectedPanelBrand', qty: calcPanelsCount, unitPrice: panelUnit),
        InvoiceLineItem(name: 'غطاس وعاكس ضخ (${calcPumpKw.toStringAsFixed(1)} kW) — $selectedPumpBrand ($selectedInverterBrand)', qty: 1, unitPrice: pumpUnit),
        InvoiceLineItem(name: 'مراوح الغطاس ($calcImpellers مراوح) — $selectedImpellerBrand', qty: 1, unitPrice: impUnit),
        InvoiceLineItem(name: 'كابل غطاس ($calcCableMm2 mm²) — $selectedCableBrand', qty: calcCableMeters, unitPrice: cableUnit),
      ]);
    } else if (lastStudyKind == 'factory') {
      final double invUnit = ((calcInverterKva * 95.0) * mult * 100).round() / 100;
      invoiceItems.addAll([
        InvoiceLineItem(name: 'ألواح شمسية (${calcPanelWatts}W) — $selectedPanelBrand', qty: calcPanelsCount, unitPrice: panelUnit),
        InvoiceLineItem(name: 'إنفرتر صناعي ($calcInverterKva kVA) — $selectedInverterBrand', qty: 1, unitPrice: invUnit),
        InvoiceLineItem(name: 'كابل تغذية ($calcCableMm2 mm²) — $selectedCableBrand', qty: calcCableMeters, unitPrice: cableUnit),
      ]);
    } else {
      final double invUnit = ((calcInverterKva * 92.0) * mult * 100).round() / 100;
      final double batFactor = selectedBatteryBrand == 'ليثيوم' ? 145.0 : (selectedBatteryBrand == 'جيل' ? 95.0 : 75.0);
      final double batUnit = ((calcBatteryKwhEach * batFactor) * mult * 100).round() / 100;
      invoiceItems.addAll([
        InvoiceLineItem(name: 'ألواح شمسية (${calcPanelWatts}W) — $selectedPanelBrand', qty: calcPanelsCount, unitPrice: panelUnit),
        InvoiceLineItem(name: 'إنفرتر ($calcInverterKva kVA) — $selectedInverterBrand', qty: 1, unitPrice: invUnit),
        InvoiceLineItem(name: 'بطارية (${calcBatteryKwhEach.toStringAsFixed(2)} kWh) — $selectedBatteryBrand', qty: calcBatteriesCount, unitPrice: batUnit),
        InvoiceLineItem(name: 'كابلات الألواح والبطاريات ($calcCableMm2 mm²) — $selectedCableBrand', qty: calcCableMeters, unitPrice: cableUnit),
      ]);
    }
    if (lastWithGrounding) {
      invoiceItems.add(
        InvoiceLineItem(name: 'منظومة التاريض ( الصواعق ) الكاملة', qty: 1, unitPrice: (140.0 * mult * 100).round() / 100),
      );
    }
  }
}

class SamBrandLogo extends StatelessWidget {
  final double size;
  const SamBrandLogo({super.key, this.size = 54});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF5B014), width: 1.8),
        boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wb_sunny_rounded, color: const Color(0xFFF5B014), size: size * 0.44),
          Text('SAM', style: TextStyle(fontSize: size * 0.19, fontWeight: FontWeight.w900, color: const Color(0xFF0D3B46), height: 1.0)),
        ],
      ),
    );
  }
}

class InstantCloseDropdownField extends StatelessWidget {
  final String label, hintText;
  final String? value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;
  final bool isRequired, hasError;
  const InstantCloseDropdownField({
    super.key,
    required this.label,
    required this.hintText,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isRequired = true,
    this.hasError = false,
  });

  void _openPickerSheet(BuildContext context) {
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0D3B46))),
                    IconButton(onPressed: () => Navigator.of(sheetCtx).pop(), icon: const Icon(Icons.close)),
                  ],
                ),
                const Divider(),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetCtx).size.height * 0.55),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (ctx, idx) {
                      final item = items[idx];
                      final isSelected = item.value == value;
                      return ListTile(
                        selected: isSelected,
                        selectedTileColor: const Color(0xFFEAF7F0),
                        title: DefaultTextStyle.merge(
                          style: TextStyle(fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600, color: const Color(0xFF132A31), fontSize: 14.5),
                          child: item.child,
                        ),
                        trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFF2E8B57)) : null,
                        onTap: () => Navigator.of(sheetCtx).pop(item.value),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((selectedVal) {
      if (selectedVal != null) onChanged(selectedVal);
    });
  }

  @override
  Widget build(BuildContext context) {
    String displayText = hintText;
    if (value != null) {
      for (final it in items) {
        if (it.value == value && it.child is Text) {
          displayText = (it.child as Text).data ?? hintText;
          break;
        }
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(child: Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46)))),
            if (isRequired) const Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: () => _openPickerSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: hasError ? const Color(0x24DC2626) : Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: hasError ? Colors.red : (value == null && isRequired ? const Color(0xFFCBD5E1) : const Color(0xFF2E8B57)),
                width: hasError ? 1.8 : 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    displayText,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: value == null ? FontWeight.w500 : FontWeight.w700,
                      color: value == null ? const Color(0xFF64748B) : const Color(0xFF132A31),
                    ),
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Color(0xFF0D3B46)),
              ],
            ),
          ),
        ),
        if (hasError)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('تعبئة الحقل مطلوب', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.w800)),
          ),
      ],
    );
  }
}

class BottomScreenActionsBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback? onSaveStudy;
  final String saveLabel;
  const BottomScreenActionsBar({super.key, required this.onBack, this.onSaveStudy, this.saveLabel = 'حفظ الدراسة'});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey.shade300))),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('رجوع', style: TextStyle(fontWeight: FontWeight.w800)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0D3B46),
                  side: const BorderSide(color: Color(0xFF0D3B46), width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                ),
              ),
            ),
            if (onSaveStudy != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onSaveStudy,
                  icon: const Icon(Icons.save),
                  label: Text(saveLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E8B57),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SamAuthGateScreen extends StatefulWidget {
  const SamAuthGateScreen({super.key});
  @override
  State<SamAuthGateScreen> createState() => _SamAuthGateScreenState();
}

class _SamAuthGateScreenState extends State<SamAuthGateScreen> {
  final _accCtrl = TextEditingController(text: 'sadekmushwar@gmail.com');
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  String? _err;

  void _enterMenu({required bool guest, required String account}) {
    final st = SamAppState.instance;
    st.isGuest = guest;
    st.activeAccount = guest ? 'guest' : account.trim().toLowerCase();
    st.activeRole = (!guest && st.activeAccount == 'sadekmushwar@gmail.com') ? 'admin' : 'user';
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SamHomeMenuScreen()));
  }

  void _openRegisterSheet() {
    final fnCtrl = TextEditingController(), lnCtrl = TextEditingController(), emCtrl = TextEditingController(), phCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('انشاء حساب جديد', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
              const SizedBox(height: 10),
              TextField(controller: fnCtrl, decoration: _inputDeco('الاسم الاول *')),
              const SizedBox(height: 8),
              TextField(controller: lnCtrl, decoration: _inputDeco('اللقب *')),
              const SizedBox(height: 8),
              TextField(controller: emCtrl, keyboardType: TextInputType.emailAddress, decoration: _inputDeco('الايميل *')),
              const SizedBox(height: 8),
              TextField(controller: phCtrl, keyboardType: TextInputType.phone, decoration: _inputDeco('رقم الهاتف *')),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  if (fnCtrl.text.trim().isEmpty || lnCtrl.text.trim().isEmpty || !emCtrl.text.contains('@') || phCtrl.text.trim().isEmpty) {
                    ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(content: Text('يرجى تعبئة الاسم الاول واللقب والايميل ورقم الهاتف.')));
                    return;
                  }
                  Navigator.of(ctx).pop();
                  _enterMenu(guest: false, account: emCtrl.text.trim());
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E8B57), foregroundColor: Colors.white),
                child: const Text('✓ تأكيد إنشاء الحساب', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openOtpSheet() {
    final mailCtrl = TextEditingController(text: _accCtrl.text.trim()), codeCtrl = TextEditingController(), newPwdCtrl = TextEditingController();
    String? generatedOtp;
    bool sent = false;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setSheet) => Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(sCtx).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('إعادة كلمة السر عبر OTP', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                const SizedBox(height: 10),
                TextField(controller: mailCtrl, decoration: _inputDeco('البريد الإلكتروني *')),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    if (!mailCtrl.text.contains('@')) return;
                    generatedOtp = (100000 + (DateTime.now().millisecondsSinceEpoch % 900000)).toString();
                    setSheet(() => sent = true);
                    ScaffoldMessenger.of(sCtx).showSnackBar(SnackBar(content: Text('تم إرسال OTP: $generatedOtp')));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white),
                  child: const Text('إرسال رمز OTP إلى الإيميل'),
                ),
                if (sent) ...[
                  const SizedBox(height: 8),
                  TextField(controller: codeCtrl, decoration: _inputDeco('أدخل رمز OTP')),
                  const SizedBox(height: 8),
                  TextField(controller: newPwdCtrl, obscureText: true, decoration: _inputDeco('كلمة السر الجديدة')),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      if (codeCtrl.text.trim() != generatedOtp || newPwdCtrl.text.length < 4) return;
                      _passCtrl.text = newPwdCtrl.text;
                      Navigator.of(sCtx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم تحديث كلمة السر.')));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E8B57), foregroundColor: Colors.white),
                    child: const Text('تأكيد OTP وتحديث كلمة السر'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('تسجيل الدخول — Sam Energy V8.54 Test', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFD2DFE3))),
            child: const Row(
              children: [
                SamBrandLogo(size: 56),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('حاسبه المنظومة الشمسية سام انرجي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                      SizedBox(height: 3),
                      Text('Sam Energy • V8.54 Test', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF2E8B57))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _sectionCard(
            title: 'بيانات الدخول',
            children: [
              TextField(controller: _accCtrl, decoration: _inputDeco('البريد الإلكتروني / رمز المستخدم')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(controller: _passCtrl, obscureText: _obscure, decoration: _inputDeco('كلمة السر'))),
                  IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off)),
                ],
              ),
              Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _openOtpSheet, child: const Text('نسيت كلمة السر ؟', style: TextStyle(fontWeight: FontWeight.w800)))),
              if (_err != null) Text(_err!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700)),
              ElevatedButton(
                onPressed: () {
                  if (_accCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
                    setState(() => _err = 'يرجى إدخال البريد الإلكتروني وكلمة السر.');
                    return;
                  }
                  _enterMenu(guest: false, account: _accCtrl.text.trim());
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                child: const Text('تسجيل الدخول', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => _enterMenu(guest: true, account: 'guest'),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E8B57), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                child: const Text('دخول ك زائر', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: _openRegisterSheet,
                style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFF0D3B46), padding: const EdgeInsets.symmetric(vertical: 10)),
                child: const Column(
                  children: [
                    Text('انشاء حساب', style: TextStyle(fontWeight: FontWeight.w800)),
                    Text('لا املك حساب', style: TextStyle(fontSize: 11, color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SamHomeMenuScreen extends StatelessWidget {
  const SamHomeMenuScreen({super.key});
  void _go(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final tiles = [
      ('🏠', 'المنظومة المنزلية', 'إضافة الأدوات وحساب الألواح والإنفرتر والبطاريات', true, () => _go(context, const HomeSolarScreen())),
      ('🏭', 'المصانع والورش', 'إضافة المعدات وحساب الأحمال (HP / kW) والإنفرتر الصناعي', false, () => _go(context, const FactorySolarScreen())),
      ('💧', 'الغطاسات ورفع المياه', 'حساب التدفق، الارتفاع (TDH)، قدرة الغطاس، والمراوح', false, () => _go(context, const WaterPumpScreen())),
      ('🏪', 'متاجر المنظومات الشمسية', 'تصفح المتاجر المعتمدة وعرض الفاتورة التفصيلية', false, () => _go(context, const SamStoreScreen())),
      ('📂', 'سجل الدراسات', 'حفظ الدراسات المحسوبة والبحث والمراجعة', false, () => _go(context, const StudiesHistoryScreen())),
      ('📘', 'تعليمات', 'دليل مكونات النظام الشمسي، الحساب، والتأريض', false, () => _go(context, const SamInstructionsScreen())),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        title: const Text('Sam Energy • V8.54 Test', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SamAuthGateScreen())),
            child: const Text('تغيير الحساب', style: TextStyle(color: Color(0xFFF5B014), fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFFFFF), Color(0xFFF4EFE4)],
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD2DFE3), width: 1.4),
            ),
            child: const Row(
              children: [
                SamBrandLogo(size: 62),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('حاسبه المنظومة الشمسية سام انرجي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                      SizedBox(height: 3),
                      Text('Sam Energy • سام انرجي', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF2E8B57))),
                      SizedBox(height: 4),
                      Text('المنظومات الشمسية • الغطاسات ورفع المياه • المتجر الذكي', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: tiles.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.04),
            itemBuilder: (ctx, i) {
              final item = tiles[i];
              final isPrimary = item.$4;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: item.$5,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isPrimary ? const Color(0xFF0D3B46) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: isPrimary ? const Color(0xFFF5B014) : const Color(0xFFD2DFE3), width: 1.6),
                    boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 6, offset: Offset(0, 2))],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(item.$1, style: const TextStyle(fontSize: 30)),
                      const SizedBox(height: 8),
                      Text(item.$2, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: isPrimary ? Colors.white : const Color(0xFF0D3B46))),
                      const SizedBox(height: 4),
                      Text(item.$3, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: isPrimary ? const Color(0xFFE2E8F0) : const Color(0xFF64748B))),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFD2DFE3))),
            child: const Text('حاسبه المنظومة الشمسية سام انرجي • Sam Energy — جميع الحقوق محفوظة © 2026', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF475569))),
          ),
        ],
      ),
    );
  }
}

void showQuoteOrGuestPrompt(BuildContext context, VoidCallback onAllowedOpenQuote) {
  if (SamAppState.instance.isGuest) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تنبيه الدخول', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
          content: const Text('يجب تسجيل الدخول الى حسابك لاظهار فاتورة عرض السعر', style: TextStyle(fontWeight: FontWeight.w700)),
          actions: [
            TextButton(onPressed: () { Navigator.of(ctx).pop(); Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SamAuthGateScreen())); }, child: const Text('تسجيل الدخول', style: TextStyle(fontWeight: FontWeight.w800))),
            TextButton(onPressed: () { Navigator.of(ctx).pop(); Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SamAuthGateScreen())); }, child: const Text('لا املك حساب انشاء حساب جديد', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2E8B57)))),
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('إغلاق الرسالة', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800))),
          ],
        ),
      ),
    );
    return;
  }

  final phoneCtrl = TextEditingController(text: SamAppState.instance.lastClientPhone);
  final noteCtrl = TextEditingController(text: SamAppState.instance.lastNote);
  String chosenStore = SamAppState.instance.lastStoreName;
  String installOpt = SamAppState.instance.lastWithInstall ? 'with_install' : 'without_install';
  String groundOpt = SamAppState.instance.lastWithGrounding ? 'with_grounding' : 'without_grounding';
  String panelBrand = SamAppState.instance.selectedPanelBrand;
  String batBrand = SamAppState.instance.selectedBatteryBrand;
  String invBrand = SamAppState.instance.selectedInverterBrand;
  String pumpBrand = SamAppState.instance.selectedPumpBrand;
  String impBrand = SamAppState.instance.selectedImpellerBrand;
  String cableBrand = SamAppState.instance.selectedCableBrand;
  final kind = SamAppState.instance.lastStudyKind;
  final isAluminum = SamAppState.instance.lastCableMetal == 'aluminum';
  final invChoices = kind == 'pump' ? ['Growatt', 'SOFAR', 'Huawei'] : ['Deye', 'Growatt', 'SOFAR', 'Huawei'];
  if (!invChoices.contains(invBrand)) invBrand = invChoices.first;
  final cableChoices = isAluminum ? ['نوكبا سعودر', 'نوكيا صيني'] : ['اسباني', 'بحرة سعودي', 'ماليزي', 'صيني'];
  if (!cableChoices.contains(cableBrand)) cableBrand = cableChoices.first;

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (sCtx, setSheet) => Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(sCtx).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('فاتورة عرض السعر', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                const SizedBox(height: 10),
                TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: _inputDeco('رقم هاتف التواصل *')),
                const SizedBox(height: 10),
                InstantCloseDropdownField(
                  label: 'اختر المتجر',
                  hintText: '-- اختر المتجر --',
                  value: chosenStore,
                  items: SamAppState.stores.map((s) => DropdownMenuItem(value: s.name, child: Text('${s.icon} ${s.name}'))).toList(),
                  onChanged: (v) => setSheet(() => chosenStore = v ?? chosenStore),
                ),
                const SizedBox(height: 10),
                _sectionCard(
                  title: 'ماركة المنظومة',
                  children: [
                    InstantCloseDropdownField(
                      label: kind == 'home' ? 'ماركة الألواح' : 'ماركة الألواح الشمسية',
                      hintText: '-- اختر الماركة --',
                      value: panelBrand,
                      items: const [
                        DropdownMenuItem(value: 'تارينا', child: Text('تارينا')),
                        DropdownMenuItem(value: 'جينكو', child: Text('جينكو')),
                        DropdownMenuItem(value: 'جي اي', child: Text('جي اي')),
                      ],
                      onChanged: (v) => setSheet(() => panelBrand = v ?? panelBrand),
                    ),
                    if (kind == 'home') ...[
                      const SizedBox(height: 8),
                      InstantCloseDropdownField(
                        label: 'ماركة البطارية',
                        hintText: '-- اختر الماركة --',
                        value: batBrand,
                        items: const [
                          DropdownMenuItem(value: 'ليثيوم', child: Text('ليثيوم')),
                          DropdownMenuItem(value: 'جيل', child: Text('جيل')),
                          DropdownMenuItem(value: 'اسيت', child: Text('اسيت')),
                        ],
                        onChanged: (v) => setSheet(() => batBrand = v ?? batBrand),
                      ),
                    ],
                    const SizedBox(height: 8),
                    InstantCloseDropdownField(
                      label: 'ماركة الانفرتر',
                      hintText: '-- اختر الماركة --',
                      value: invBrand,
                      items: invChoices.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                      onChanged: (v) => setSheet(() => invBrand = v ?? invBrand),
                    ),
                    if (kind == 'pump') ...[
                      const SizedBox(height: 8),
                      InstantCloseDropdownField(
                        label: 'ماركة الغطاس',
                        hintText: '-- اختر الماركة --',
                        value: pumpBrand,
                        items: const [
                          DropdownMenuItem(value: 'اسباني', child: Text('اسباني')),
                          DropdownMenuItem(value: 'تركي', child: Text('تركي')),
                          DropdownMenuItem(value: 'هندي', child: Text('هندي')),
                          DropdownMenuItem(value: 'صيني', child: Text('صيني')),
                        ],
                        onChanged: (v) => setSheet(() => pumpBrand = v ?? pumpBrand),
                      ),
                      const SizedBox(height: 8),
                      InstantCloseDropdownField(
                        label: 'ماركة المراوح',
                        hintText: '-- اختر الماركة --',
                        value: impBrand,
                        items: const [
                          DropdownMenuItem(value: 'اسباني', child: Text('اسباني')),
                          DropdownMenuItem(value: 'تركي', child: Text('تركي')),
                          DropdownMenuItem(value: 'هندي', child: Text('هندي')),
                          DropdownMenuItem(value: 'صيني', child: Text('صيني')),
                        ],
                        onChanged: (v) => setSheet(() => impBrand = v ?? impBrand),
                      ),
                    ],
                    const SizedBox(height: 8),
                    InstantCloseDropdownField(
                      label: 'ماركة الاسلاك',
                      hintText: '-- اختر الماركة --',
                      value: cableBrand,
                      items: cableChoices.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setSheet(() => cableBrand = v ?? cableBrand),
                    ),
                  ],
                ),
                InstantCloseDropdownField(
                  label: 'خيار التركيب',
                  hintText: '-- اختر --',
                  value: installOpt,
                  items: const [
                    DropdownMenuItem(value: 'with_install', child: Text('مع التركيب (+12%)')),
                    DropdownMenuItem(value: 'without_install', child: Text('بدون تركيب')),
                  ],
                  onChanged: (v) => setSheet(() => installOpt = v ?? installOpt),
                ),
                const SizedBox(height: 10),
                InstantCloseDropdownField(
                  label: 'خيار منظومة التاريض ( الصواعق )',
                  hintText: '-- اختر --',
                  value: groundOpt,
                  items: const [
                    DropdownMenuItem(value: 'with_grounding', child: Text('مع منظومة التاريض ( الصواعق )')),
                    DropdownMenuItem(value: 'without_grounding', child: Text('بدون منظومة التاريض ( الصواعق )')),
                  ],
                  onChanged: (v) => setSheet(() => groundOpt = v ?? groundOpt),
                ),
                const SizedBox(height: 10),
                TextField(controller: noteCtrl, maxLines: 2, decoration: _inputDeco('ملاحظة')),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (phoneCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(sCtx).showSnackBar(const SnackBar(content: Text('يرجى إدخال رقم هاتف التواصل.')));
                      return;
                    }
                    final st = SamAppState.instance;
                    st.lastClientPhone = phoneCtrl.text.trim();
                    st.lastStoreName = chosenStore;
                    st.lastWithInstall = installOpt == 'with_install';
                    st.lastWithGrounding = groundOpt == 'with_grounding';
                    st.selectedPanelBrand = panelBrand;
                    st.selectedBatteryBrand = batBrand;
                    st.selectedInverterBrand = invBrand;
                    st.selectedPumpBrand = pumpBrand;
                    st.selectedImpellerBrand = impBrand;
                    st.selectedCableBrand = cableBrand;
                    st.lastNote = noteCtrl.text.trim();
                    st.buildInvoiceForCurrentStudy();
                    Navigator.of(sCtx).pop();
                    onAllowedOpenQuote();
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 12)),
                  child: const Text('🧾 تأكيد الإرسال وعرض الفاتورة', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _ApplianceItem {
  final String name;
  final int qty;
  final double watts;
  final double dayHours;
  final double nightHours;
  const _ApplianceItem({required this.name, required this.qty, required this.watts, required this.dayHours, required this.nightHours});
  double get totalWatts => qty * watts;
  double get dayWh => totalWatts * dayHours;
  double get nightWh => totalWatts * nightHours;
  double get totalWh => dayWh + nightWh;
}

class HomeSolarScreen extends StatefulWidget {
  const HomeSolarScreen({super.key});
  @override
  State<HomeSolarScreen> createState() => _HomeSolarScreenState();
}

class _HomeSolarScreenState extends State<HomeSolarScreen> {
  String? _psh, _bat, _volt, _panelW, _pvMetal, _batMetal;
  final _pvDistCtrl = TextEditingController(), _batDistCtrl = TextEditingController();

  String? _presetDevice;
  final _customNameCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _wattsCtrl = TextEditingController();
  final _dayHrsCtrl = TextEditingController(text: '4');
  final _nightHrsCtrl = TextEditingController(text: '4');

  final List<_ApplianceItem> _appliances = [
    const _ApplianceItem(name: 'إنارة LED', qty: 6, watts: 15, dayHours: 1, nightHours: 5),
    const _ApplianceItem(name: 'ثلاجة منزلية', qty: 1, watts: 180, dayHours: 6, nightHours: 6),
    const _ApplianceItem(name: 'شاشة تلفزيون', qty: 1, watts: 110, dayHours: 3, nightHours: 4),
  ];

  static const Map<String, double> _devicePresets = {
    'إنارة LED': 15,
    'ثلاجة منزلية': 180,
    'فريزر': 220,
    'شاشة تلفزيون': 110,
    'غسالة ملابس': 500,
    'مروحة سقف': 75,
    'مكيف انفرتر 1 طن': 1100,
    'مكيف انفرتر 1.5 طن': 1500,
    'راوتر إنترنت': 20,
    'جهاز كمبيوتر': 250,
    'أداة مخصصة': 0,
  };

  bool _hasError = false;
  String? _summary;

  void _addAppliance() {
    final chosenName = (_presetDevice == null || _presetDevice == 'أداة مخصصة')
        ? (_customNameCtrl.text.trim().isEmpty ? 'جهاز منزلي' : _customNameCtrl.text.trim())
        : _presetDevice!;
    final q = int.tryParse(_qtyCtrl.text.trim()) ?? 1;
    final w = double.tryParse(_wattsCtrl.text.trim());
    final dH = double.tryParse(_dayHrsCtrl.text.trim()) ?? 0;
    final nH = double.tryParse(_nightHrsCtrl.text.trim()) ?? 0;
    if (q <= 0 || w == null || w <= 0 || (dH + nH) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى إدخال العدد والقدرة (واط) وساعات التشغيل النهارية أو الليلية.')));
      return;
    }
    setState(() {
      _appliances.add(_ApplianceItem(name: chosenName, qty: q, watts: w, dayHours: dH, nightHours: nH));
      _customNameCtrl.clear();
      _wattsCtrl.clear();
      _qtyCtrl.text = '1';
    });
  }

  int _calcCableMm2(double amps, double dist, double volt, String metal, double dropPct) {
    const sizes = [2.5, 4.0, 6.0, 10.0, 16.0, 25.0, 35.0, 50.0, 70.0, 95.0, 120.0];
    final rho = metal == 'copper' ? 0.0175 : 0.0283;
    final exact = (2.0 * dist * amps * rho) / ((volt * (dropPct / 100.0)).clamp(0.1, 9999.0));
    for (final s in sizes) {
      if (s >= exact) return s.toInt();
    }
    return 120;
  }

  void _calc() {
    final pvD = double.tryParse(_pvDistCtrl.text.trim()), batD = double.tryParse(_batDistCtrl.text.trim());
    if (_psh == null || _bat == null || _volt == null || _panelW == null || _pvMetal == null || _batMetal == null || pvD == null || batD == null || _appliances.isEmpty) {
      setState(() => _hasError = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يوجد حقول لم يتم تعبئته أو قائمة الأدوات فارغة')));
      return;
    }
    setState(() => _hasError = false);
    final psh = double.parse(_psh!), pW = double.parse(_panelW!);

    double totalWatts = 0, totalWh = 0, nightWh = 0;
    for (final item in _appliances) {
      totalWatts += item.totalWatts;
      totalWh += item.totalWh;
      nightWh += item.nightWh;
    }

    final panels = (((totalWh / psh) * 1.25) / pW).ceil().clamp(1, 500);
    final sysV = _volt == 'auto' ? (totalWatts >= 3500 ? 48 : 24) : int.parse(_volt!);
    final invKva = ((totalWatts * 1.35) / 1000.0).ceil().clamp(3, 100);
    final dod = _bat == 'lithium' ? 0.85 : 0.50;
    final reqBatKwh = (nightWh / (1000.0 * dod * 0.92)).clamp(1.2, 200.0);
    final batUnitKwh = _bat == 'lithium' ? 5.12 : 2.40;
    final batCount = (reqBatKwh / batUnitKwh).ceil().clamp(1, 40);

    final pvCab = _calcCableMm2((panels * pW) / (sysV == 48 ? 120 : 60), pvD, sysV == 48 ? 120 : 60, _pvMetal!, 2.0);
    final batCab = _calcCableMm2((totalWatts.clamp(1200, 15000)) / sysV, batD, sysV.toDouble(), _batMetal!, 1.5);

    final st = SamAppState.instance;
    st.lastStudyKind = 'home';
    st.lastCableMetal = _pvMetal!;
    st.calcPanelsCount = panels;
    st.calcPanelWatts = pW.toInt();
    st.calcInverterKva = invKva;
    st.calcBatteriesCount = batCount;
    st.calcBatteryKwhEach = batUnitKwh;
    st.calcCableMm2 = pvCab > batCab ? pvCab : batCab;
    st.calcCableMeters = (pvD + batD).ceil();

    final txt = 'الأحمال: ${totalWatts.toInt()}W (${totalWh.toInt()} Wh/يوم) | الألواح: $panels لوح (${pW.toInt()}W) | الإنفرتر: $invKva kVA | البطاريات: $batCount (${reqBatKwh.toStringAsFixed(2)} kWh) | كابل PV $pvCab mm² | كابل بطاريات $batCab mm²';
    st.lastStudySummary = txt;
    setState(() => _summary = txt);
  }

  @override
  Widget build(BuildContext context) {
    double sumW = 0, sumWh = 0, sumNightWh = 0;
    for (final it in _appliances) {
      sumW += it.totalWatts;
      sumWh += it.totalWh;
      sumNightWh += it.nightWh;
    }

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, title: const Text('🏠 المنظومة المنزلية')),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
        onSaveStudy: () {
          if (_summary == null) return;
          SamAppState.instance.addStudy('منزلية', 'دراسة منظومة منزلية', _summary!);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم حفظ الدراسة.')));
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _sectionCard(
            title: '1. إضافة الأدوات والأجهزة الكهربائية',
            children: [
              InstantCloseDropdownField(
                label: 'اختر الجهاز أو أداة مخصصة',
                hintText: '-- اختر الجهاز --',
                value: _presetDevice,
                isRequired: false,
                items: _devicePresets.keys.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                onChanged: (v) => setState(() {
                  _presetDevice = v;
                  final w = _devicePresets[v ?? ''] ?? 0;
                  if (w > 0) _wattsCtrl.text = w.toInt().toString();
                }),
              ),
              if (_presetDevice == 'أداة مخصصة' || _presetDevice == null) ...[
                const SizedBox(height: 8),
                TextField(controller: _customNameCtrl, decoration: _inputDeco('اسم الأداة المخصصة')),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextField(controller: _qtyCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('العدد'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: _wattsCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('القدرة (واط)'))),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextField(controller: _dayHrsCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('ساعات النهار'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: _nightHrsCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('ساعات الليل'))),
                ],
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _addAppliance,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('إضافة الأداة إلى الجدول', style: TextStyle(fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E8B57), foregroundColor: Colors.white),
              ),
              const Divider(height: 20),
              ...List.generate(_appliances.length, (i) {
                final it = _appliances[i];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${it.name} (×${it.qty}) — ${it.totalWatts.toInt()}W', style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text('نهار: ${it.dayHours} س | ليل: ${it.nightHours} س | الإجمالي: ${it.totalWh.toInt()} Wh'),
                  trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => setState(() => _appliances.removeAt(i))),
                );
              }),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFFEAF7F0), borderRadius: BorderRadius.circular(10)),
                child: Text(
                  'إجمالي القدرة: ${sumW.toInt()} W  •  اليومي: ${sumWh.toInt()} Wh  •  الليلي: ${sumNightWh.toInt()} Wh',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0D3B46), fontSize: 12.5),
                ),
              ),
            ],
          ),
          _sectionCard(
            title: '2. إعدادات المنظومة الشمسية والكابلات',
            children: [
              InstantCloseDropdownField(
                label: 'ساعات الذروة الشمسية (PSH)',
                hintText: '-- اختر --',
                value: _psh,
                hasError: _hasError && _psh == null,
                items: const [
                  DropdownMenuItem(value: '5.5', child: Text('5.5 ساعة')),
                  DropdownMenuItem(value: '6.0', child: Text('6.0 ساعة')),
                  DropdownMenuItem(value: '6.5', child: Text('6.5 ساعة')),
                ],
                onChanged: (v) => setState(() => _psh = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'نوع البطارية',
                hintText: '-- اختر نوع البطارية --',
                value: _bat,
                hasError: _hasError && _bat == null,
                items: const [
                  DropdownMenuItem(value: 'lithium', child: Text('ليثيوم')),
                  DropdownMenuItem(value: 'gel', child: Text('جيل')),
                  DropdownMenuItem(value: 'acid', child: Text('اسيت')),
                ],
                onChanged: (v) => setState(() => _bat = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'فولتية النظام',
                hintText: '-- اختر --',
                value: _volt,
                hasError: _hasError && _volt == null,
                items: const [
                  DropdownMenuItem(value: 'auto', child: Text('تلقائي (Auto)')),
                  DropdownMenuItem(value: '24', child: Text('24 فولت')),
                  DropdownMenuItem(value: '48', child: Text('48 فولت')),
                ],
                onChanged: (v) => setState(() => _volt = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'قدرة اللوح الشمسي',
                hintText: '-- اختر --',
                value: _panelW,
                hasError: _hasError && _panelW == null,
                items: const [
                  DropdownMenuItem(value: '550', child: Text('550 واط')),
                  DropdownMenuItem(value: '585', child: Text('585 واط')),
                  DropdownMenuItem(value: '650', child: Text('650 واط')),
                ],
                onChanged: (v) => setState(() => _panelW = v),
              ),
              const SizedBox(height: 10),
              TextField(controller: _pvDistCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('مسافة الألواح للإنفرتر (متر) *', err: _hasError && _pvDistCtrl.text.trim().isEmpty)),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'نوع كابل الألواح',
                hintText: '-- اختر --',
                value: _pvMetal,
                hasError: _hasError && _pvMetal == null,
                items: const [
                  DropdownMenuItem(value: 'copper', child: Text('نحاس (Copper)')),
                  DropdownMenuItem(value: 'aluminum', child: Text('ألمنيوم (Aluminum)')),
                ],
                onChanged: (v) => setState(() => _pvMetal = v),
              ),
              const SizedBox(height: 10),
              TextField(controller: _batDistCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('مسافة البطاريات للإنفرتر (متر) *', err: _hasError && _batDistCtrl.text.trim().isEmpty)),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'نوع كابل البطاريات',
                hintText: '-- اختر --',
                value: _batMetal,
                hasError: _hasError && _batMetal == null,
                items: const [
                  DropdownMenuItem(value: 'copper', child: Text('نحاس (Copper)')),
                  DropdownMenuItem(value: 'aluminum', child: Text('ألمنيوم (Aluminum)')),
                ],
                onChanged: (v) => setState(() => _batMetal = v),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _calc,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                child: const Text('⚡ احسب المنظومة المنزلية', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
              if (_summary != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF2E8B57))),
                  child: Text(_summary!, style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => showQuoteOrGuestPrompt(
                    context,
                    () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SamStoreScreen(openInvoiceDirectly: true))),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: Colors.black),
                  child: const Text('فاتورة عرض السعر', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class FactorySolarScreen extends StatefulWidget {
  const FactorySolarScreen({super.key});
  @override
  State<FactorySolarScreen> createState() => _FactorySolarScreenState();
}

class _FactorySolarScreenState extends State<FactorySolarScreen> {
  String? _phase, _psh, _panelW, _metal;
  final _distCtrl = TextEditingController(), _hpCtrl = TextEditingController(), _hrsCtrl = TextEditingController();
  String _res = '';

  void _calc() {
    final dist = double.tryParse(_distCtrl.text.trim()), hp = double.tryParse(_hpCtrl.text.trim()), hrs = double.tryParse(_hrsCtrl.text.trim());
    if (_phase == null || _psh == null || _panelW == null || _metal == null || dist == null || hp == null || hrs == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يوجد حقول لم يتم تعبئته')));
      return;
    }
    final kw = hp * 0.746, kwhDay = kw * hrs;
    final panels = (((kwhDay / double.parse(_psh!)) * 1.22 * 1000) / double.parse(_panelW!)).ceil().clamp(1, 1000);
    final invKva = (kw * 1.4).ceil().clamp(5, 500);
    final st = SamAppState.instance;
    st.lastStudyKind = 'factory';
    st.lastCableMetal = _metal!;
    st.calcPanelsCount = panels;
    st.calcPanelWatts = int.parse(_panelW!);
    st.calcInverterKva = invKva;
    st.calcCableMeters = dist.ceil();
    st.calcCableMm2 = (kw >= 25 ? 35 : (kw >= 12 ? 16 : 10));
    final txt = 'صناعية: إنفرتر $invKva kVA | الألواح: $panels لوح (${_panelW}W) | كابل $_metal ($dist م)';
    st.lastStudySummary = txt;
    setState(() => _res = txt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, title: const Text('🏭 المصانع والورش')),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
        onSaveStudy: () {
          if (_res.isEmpty) return;
          SamAppState.instance.addStudy('صناعية', 'دراسة مصنع / ورشة', _res);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم حفظ الدراسة.')));
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _sectionCard(
            title: 'إعدادات المنشأة الصناعية',
            children: [
              InstantCloseDropdownField(
                label: 'نظام التغذية',
                hintText: '-- اختر --',
                value: _phase,
                items: const [
                  DropdownMenuItem(value: '3', child: Text('ثلاثي الطور (3-Phase 380V)')),
                  DropdownMenuItem(value: '1', child: Text('أحادي الطور (1-Phase 220V)')),
                ],
                onChanged: (v) => setState(() => _phase = v),
              ),
              const SizedBox(height: 8),
              InstantCloseDropdownField(
                label: 'ساعات الذروة (PSH)',
                hintText: '-- اختر --',
                value: _psh,
                items: const [
                  DropdownMenuItem(value: '5.5', child: Text('5.5 ساعة')),
                  DropdownMenuItem(value: '6.0', child: Text('6.0 ساعة')),
                  DropdownMenuItem(value: '6.5', child: Text('6.5 ساعة')),
                ],
                onChanged: (v) => setState(() => _psh = v),
              ),
              const SizedBox(height: 8),
              InstantCloseDropdownField(
                label: 'قدرة اللوح الشمسي',
                hintText: '-- اختر --',
                value: _panelW,
                items: const [
                  DropdownMenuItem(value: '550', child: Text('550 واط')),
                  DropdownMenuItem(value: '585', child: Text('585 واط')),
                  DropdownMenuItem(value: '650', child: Text('650 واط')),
                ],
                onChanged: (v) => setState(() => _panelW = v),
              ),
              const SizedBox(height: 8),
              InstantCloseDropdownField(
                label: 'نوع كابل التغذية',
                hintText: '-- اختر --',
                value: _metal,
                items: const [
                  DropdownMenuItem(value: 'copper', child: Text('نحاس (Copper)')),
                  DropdownMenuItem(value: 'aluminum', child: Text('ألمنيوم (Aluminum)')),
                ],
                onChanged: (v) => setState(() => _metal = v),
              ),
              const SizedBox(height: 8),
              TextField(controller: _distCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('مسافة الكابل (متر) *')),
              const SizedBox(height: 8),
              TextField(controller: _hpCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('إجمالي قدرة المحركات (HP) *')),
              const SizedBox(height: 8),
              TextField(controller: _hrsCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('ساعات التشغيل اليومية *')),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _calc,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white),
                child: const Text('🏭 احسب المنظومة الصناعية'),
              ),
              if (_res.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(_res, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => showQuoteOrGuestPrompt(
                    context,
                    () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SamStoreScreen(openInvoiceDirectly: true))),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: Colors.black),
                  child: const Text('فاتورة عرض السعر', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class WaterPumpScreen extends StatefulWidget {
  const WaterPumpScreen({super.key});
  @override
  State<WaterPumpScreen> createState() => _WaterPumpScreenState();
}

class _WaterPumpScreenState extends State<WaterPumpScreen> {
  String? _pipeSize, _panelW, _metal;
  final _depthCtrl = TextEditingController(), _tankCtrl = TextEditingController(), _flowMinCtrl = TextEditingController(), _pipeLenCtrl = TextEditingController(), _cableDistCtrl = TextEditingController(text: '40');
  bool _showElevBox = false;
  final _sLatCtrl = TextEditingController(), _sLonCtrl = TextEditingController(), _eLatCtrl = TextEditingController(), _eLonCtrl = TextEditingController();
  String _elevNote = '', _res = '';

  void _applyAutoElevation() {
    final sLat = double.tryParse(_sLatCtrl.text.trim()), sLon = double.tryParse(_sLonCtrl.text.trim()), eLat = double.tryParse(_eLatCtrl.text.trim()), eLon = double.tryParse(_eLonCtrl.text.trim());
    if (sLat == null || sLon == null || eLat == null || eLon == null) {
      setState(() => _elevNote = 'أدخل خطوط الطول والعرض للبداية والنهاية أو اكتب الارتفاع يدوياً.');
      return;
    }
    final dLatM = (eLat - sLat).abs() * 111320.0, dLonM = (eLon - sLon).abs() * 111320.0;
    final distM = math.sqrt(dLatM * dLatM + dLonM * dLonM);
    final rounded = ((distM * 0.05 + 5.0) * 10).round() / 10.0;
    _tankCtrl.text = rounded.toString();
    setState(() => _elevNote = '✓ تم تعبئة الارتفاع ($rounded متر) ويمكنك تعديله يدوياً.');
  }

  void _calcPump() {
    final d = double.tryParse(_depthCtrl.text.trim()), t = double.tryParse(_tankCtrl.text.trim()), f = double.tryParse(_flowMinCtrl.text.trim()), pLen = double.tryParse(_pipeLenCtrl.text.trim());
    final cabDist = double.tryParse(_cableDistCtrl.text.trim()) ?? (d ?? 40.0);
    if (_pipeSize == null || _panelW == null || _metal == null || d == null || t == null || f == null || pLen == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يوجد حقول لم يتم تعبئته')));
      return;
    }
    const diamMap = {'0.25': 0.010, '0.5': 0.015, '1': 0.025, '2': 0.050, '3': 0.080, '4': 0.100, '6': 0.150};
    final diamM = diamMap[_pipeSize!] ?? 0.050;
    final flowHr = (f * 60) / 1000.0;
    final vel = (flowHr / 3600.0) / (3.14159265 * (diamM / 2.0) * (diamM / 2.0));
    var friction = 0.016 * ((d + t + pLen) / (diamM < 0.008 ? 0.008 : diamM)) * ((vel * vel) / (2 * 9.81));
    final minFr = (pLen * 0.024) + ((d + t) * 0.012);
    if (friction < minFr) friction = minFr;
    final tdh = d + t + friction;
    final rawKw = (flowHr * tdh) / (367 * 0.62);
    const stdKw = [1.1, 1.5, 2.2, 3.0, 4.0, 5.5, 7.5, 9.2, 11.0, 15.0, 18.5, 22.0, 30.0, 37.0, 45.0];
    double pumpKw = 45.0;
    for (final k in stdKw) {
      if (k >= rawKw * 0.96) {
        pumpKw = k;
        break;
      }
    }
    final hp = (pumpKw / 0.746).toStringAsFixed(1);
    final isLarge = flowHr >= 10 || pumpKw >= 5.5 || (double.tryParse(_pipeSize!) ?? 0) >= 2;
    final impellers = ((tdh / (isLarge ? 19.5 : 10.5)).round()).clamp(1, 50);
    final panels = (((pumpKw * 1.35) * 1000) / double.parse(_panelW!)).ceil().clamp(1, 500);

    final st = SamAppState.instance;
    st.lastStudyKind = 'pump';
    st.lastCableMetal = _metal!;
    st.calcPanelsCount = panels;
    st.calcPanelWatts = int.parse(_panelW!);
    st.calcPumpKw = pumpKw;
    st.calcImpellers = impellers;
    st.calcCableMeters = cabDist.ceil();
    st.calcCableMm2 = (pumpKw >= 15 ? 25 : (pumpKw >= 7.5 ? 16 : 10));

    final txt = 'الغطاس: ${pumpKw.toStringAsFixed(1)} kW ($hp HP) | المراوح: $impellers | الاحتكاك: ${friction.toStringAsFixed(1)} م | TDH: ${tdh.toStringAsFixed(1)} م | كابل ($cabDist م) | الألواح: $panels لوح';
    st.lastStudySummary = txt;
    setState(() => _res = txt);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, title: const Text('💧 الغطاسات ورفع المياه')),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
        onSaveStudy: () {
          if (_res.isEmpty) return;
          SamAppState.instance.addStudy('غطاس', 'دراسة غطاس ورفع مياه', _res);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم حفظ الدراسة.')));
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _sectionCard(
            title: 'بيانات البئر والغطاس وخط الضخ',
            children: [
              TextField(controller: _depthCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('العمق الديناميكي (متر) *')),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextField(controller: _tankCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('الارتفاع فوق سطح الأرض (متر) *'))),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    onPressed: () => setState(() => _showElevBox = !_showElevBox),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: Colors.black),
                    child: const Text('📐 حساب الارتفاع الي', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              if (_showElevBox) ...[
                const SizedBox(height: 8),
                _sectionCard(
                  title: 'موقع البداية والنهاية (إحداثيات أو إدخال يدوي)',
                  children: [
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _sLatCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('بداية Lat'))),
                        const SizedBox(width: 6),
                        Expanded(child: TextField(controller: _sLonCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('بداية Lon'))),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: _eLatCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('نهاية Lat'))),
                        const SizedBox(width: 6),
                        Expanded(child: TextField(controller: _eLonCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('نهاية Lon'))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(onPressed: _applyAutoElevation, child: const Text('✓ احتساب وتعبئة الارتفاع (متر)')),
                    if (_elevNote.isNotEmpty) Text(_elevNote, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              TextField(controller: _flowMinCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('التدفق (لتر / دقيقة) *')),
              const SizedBox(height: 8),
              TextField(controller: _pipeLenCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('طول خط الضخ (متر) *')),
              const SizedBox(height: 8),
              InstantCloseDropdownField(
                label: 'حجم خط الضخ',
                hintText: '-- اختر --',
                value: _pipeSize,
                items: const [
                  DropdownMenuItem(value: '0.25', child: Text('ربع هنش — 1/4"')),
                  DropdownMenuItem(value: '0.5', child: Text('نصف هنش — 1/2"')),
                  DropdownMenuItem(value: '1', child: Text('1 هنش')),
                  DropdownMenuItem(value: '2', child: Text('2 هنش')),
                  DropdownMenuItem(value: '3', child: Text('3 هنش')),
                  DropdownMenuItem(value: '4', child: Text('4 هنش')),
                  DropdownMenuItem(value: '6', child: Text('6 هنش')),
                ],
                onChanged: (v) => setState(() => _pipeSize = v),
              ),
              const SizedBox(height: 8),
              InstantCloseDropdownField(
                label: 'قدرة اللوح الشمسي',
                hintText: '-- اختر --',
                value: _panelW,
                items: const [
                  DropdownMenuItem(value: '550', child: Text('550 واط')),
                  DropdownMenuItem(value: '585', child: Text('585 واط')),
                  DropdownMenuItem(value: '650', child: Text('650 واط')),
                ],
                onChanged: (v) => setState(() => _panelW = v),
              ),
              const SizedBox(height: 8),
              InstantCloseDropdownField(
                label: 'نوع كابل الغطاس',
                hintText: '-- اختر --',
                value: _metal,
                items: const [
                  DropdownMenuItem(value: 'copper', child: Text('نحاس (Copper)')),
                  DropdownMenuItem(value: 'aluminum', child: Text('ألمنيوم (Aluminum)')),
                ],
                onChanged: (v) => setState(() => _metal = v),
              ),
              const SizedBox(height: 8),
              TextField(controller: _cableDistCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('طول / مسافة كابل الغطاس (متر)')),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _calcPump,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white),
                child: const Text('💧 احسب الغطاس والمنظومة وخط الضخ'),
              ),
              if (_res.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(_res, style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => showQuoteOrGuestPrompt(
                    context,
                    () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SamStoreScreen(openInvoiceDirectly: true))),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: Colors.black),
                  child: const Text('فاتورة عرض السعر', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class SamStoreScreen extends StatefulWidget {
  final bool openInvoiceDirectly;
  const SamStoreScreen({super.key, this.openInvoiceDirectly = false});
  @override
  State<SamStoreScreen> createState() => _SamStoreScreenState();
}

class _SamStoreScreenState extends State<SamStoreScreen> {
  final _phoneCtrl = TextEditingController(text: SamAppState.instance.lastClientPhone);
  String _store = SamAppState.instance.lastStoreName;
  bool _showInv = false, _sent = false;

  @override
  void initState() {
    super.initState();
    _showInv = widget.openInvoiceDirectly;
    SamAppState.instance.buildInvoiceForCurrentStudy();
  }

  @override
  Widget build(BuildContext context) {
    final st = SamAppState.instance;
    double sub = 0;
    for (final it in st.invoiceItems) {
      sub += it.total;
    }
    final fee = st.lastWithInstall ? (sub * 0.12) : 0.0;
    final grand = sub + fee;

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, title: const Text('🏪 متاجر المنظومات الشمسية')),
      bottomNavigationBar: BottomScreenActionsBar(onBack: () => Navigator.of(context).pop()),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _sectionCard(
            title: 'اختر المتجر المعتمد (شبكة المتاجر)',
            children: [
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: SamAppState.stores.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.15),
                itemBuilder: (ctx, idx) {
                  final s = SamAppState.stores[idx];
                  final selected = s.name == _store;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() {
                      _store = s.name;
                      st.lastStoreName = _store;
                      st.buildInvoiceForCurrentStudy();
                    }),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFFEAF7F0) : const Color(0xFFFAFBFD),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: selected ? const Color(0xFF2E8B57) : const Color(0xFFD2DFE3), width: selected ? 2.2 : 1.2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: s.accentColor.withOpacity(0.14),
                            child: Text(s.icon, style: const TextStyle(fontSize: 22)),
                          ),
                          const SizedBox(height: 6),
                          Text(s.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: selected ? const Color(0xFF0D3B46) : const Color(0xFF1E293B))),
                          const SizedBox(height: 2),
                          Text(s.city, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          _sectionCard(
            title: 'فاتورة عرض السعر التفصيلية',
            children: [
              InstantCloseDropdownField(
                label: 'المتجر المختار',
                hintText: '-- اختر المتجر --',
                value: _store,
                items: SamAppState.stores.map((k) => DropdownMenuItem(value: k.name, child: Text('${k.icon} ${k.name}'))).toList(),
                onChanged: (v) => setState(() {
                  _store = v ?? _store;
                  st.lastStoreName = _store;
                  st.buildInvoiceForCurrentStudy();
                }),
              ),
              const SizedBox(height: 8),
              TextField(controller: _phoneCtrl, keyboardType: TextInputType.phone, decoration: _inputDeco('رقم هاتف التواصل *')),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  st.lastClientPhone = _phoneCtrl.text.trim();
                  st.buildInvoiceForCurrentStudy();
                  setState(() => _showInv = true);
                },
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: Colors.black),
                child: const Text('🧾 عرض الفاتورة بالتكلفة الإجمالية', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              if (_showInv) ...[
                const Divider(),
                if (st.lastStudySummary.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('ملخص الدراسة: ${st.lastStudySummary}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46))),
                  ),
                ...st.invoiceItems.map((it) => ListTile(
                      dense: true,
                      title: Text(it.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('الكمية: ${it.qty} × \$${it.unitPrice.toStringAsFixed(2)}'),
                      trailing: Text('\$${it.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    )),
                if (st.lastWithInstall) Text('رسوم التركيب (12%): \$${fee.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('الإجمالي الكلي التقديري: \$${grand.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🖨️ الفاتورة جاهزة للطباعة / PDF'))),
                        child: const Text('🖨️ طباعة الفاتورة PDF'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() => _sent = true),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E8B57), foregroundColor: Colors.white),
                        child: const Text('📤 إرسال الطلب للمتجر'),
                      ),
                    ),
                  ],
                ),
                if (_sent) Text('✓ تم إرسال الطلب إلى $_store بنجاح.', style: const TextStyle(color: Color(0xFF2E8B57), fontWeight: FontWeight.w800)),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class StudiesHistoryScreen extends StatefulWidget {
  const StudiesHistoryScreen({super.key});
  @override
  State<StudiesHistoryScreen> createState() => _StudiesHistoryScreenState();
}

class _StudiesHistoryScreenState extends State<StudiesHistoryScreen> {
  String _filter = 'الكل';
  @override
  Widget build(BuildContext context) {
    final all = SamAppState.instance.studies;
    final list = _filter == 'الكل' ? all : all.where((s) => s.type == _filter).toList();
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, title: const Text('📂 سجل الدراسات')),
      bottomNavigationBar: BottomScreenActionsBar(onBack: () => Navigator.of(context).pop()),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Row(
              children: ['الكل', 'منزلية', 'صناعية', 'غطاس'].map((t) => Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(label: Text(t), selected: _filter == t, onSelected: (_) => setState(() => _filter = t)),
                  )).toList(),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('لا توجد دراسات محفوظة في هذا القسم بعد.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: list.length,
                    itemBuilder: (ctx, i) => Card(
                      child: ListTile(
                        title: Text(list[i].title, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text('${list[i].dateStr}\n${list[i].details}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => setState(() => SamAppState.instance.studies.remove(list[i])),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class SamInstructionsScreen extends StatelessWidget {
  const SamInstructionsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, title: const Text('📘 تعليمات')),
      bottomNavigationBar: BottomScreenActionsBar(onBack: () => Navigator.of(context).pop()),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _sectionCard(
            title: '1. مكونات النظام الشمسي',
            children: const [
              Text('يتكون النظام الشمسي من الألواح الشمسية، منظم الشحن / الإنفرتر الهجين، البطاريات، وقواطع الحماية والكابلات المناسبة.'),
              SizedBox(height: 6),
              Text('• ساعات الذروة (PSH): تتراوح في اليمن غالباً بين 5.5 و6.5 ساعة شمسية فعالة يومياً.'),
              Text('• البطاريات: الليثيوم تتحمل عمق تفريغ حتى 85% وعمرها أطول، بينما الجيل والأسيت عمق تفريغها 50%.'),
            ],
          ),
          _sectionCard(
            title: '2. طريقة إضافة الأدوات والحساب',
            children: const [
              Text('• ادخل إلى «المنظومة المنزلية» وأضف الأجهزة واحداً تلو الآخر مع تحديد العدد والواط وساعات التشغيل النهارية والليلية.'),
              SizedBox(height: 4),
              Text('• أدخل مسافات الكابلات ونوع المعدن (نحاس أو ألمنيوم) ثم اضغط زر الحساب لاستخراج الألواح والإنفرتر والبطاريات ومقاطع الأسلاك.'),
              SizedBox(height: 4),
              Text('• اضغط «فاتورة عرض السعر» لاختيار المتجر والماركات وعرض التكلفة التقديرية التفصيلية.'),
            ],
          ),
          _sectionCard(
            title: '3. الغطاسات ورفع المياه',
            children: const [
              Text('• يعتمد اختيار قدرة الغطاس وعدد المراوح على العمق الديناميكي للبئر، ارتفاع الخزان، طول خط الضخ، ومعدل التدفق المطلوب (لتر/دقيقة).'),
              SizedBox(height: 4),
              Text('• كلما زاد طول الأنبوب أو ضاق قطره زاد الفاقد بالاحتكاك (Friction) وارتفع الضاغط الكلي (TDH).'),
            ],
          ),
          _sectionCard(
            title: '4. منظومة التاريض ( الصواعق ) والأمان',
            children: const [
              Text('• تأريض هياكل الألواح والإنفرتر وتركيب مانعات الصواعق وقواطع DC/AC يحمي المنظومة من التفريغ الكهربائي وارتفاع الجهد.'),
              SizedBox(height: 4),
              Text('• يُنصح دائماً بالالتزام بمقاطع الكابلات المحسوبة لتقليل هبوط الجهد ومنع سخونة الأسلاك.'),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _sectionCard({required String title, required List<Widget> children}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFD2DFE3))),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0D3B46))),
        const SizedBox(height: 10),
        ...children,
      ],
    ),
  );
}

InputDecoration _inputDeco(String hint, {bool err = false}) {
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: err ? const Color(0x24DC2626) : const Color(0xFFFAFBFD),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: err ? Colors.red : const Color(0xFFD2DFE3))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: err ? Colors.red : const Color(0xFFD2DFE3))),
  );
}
