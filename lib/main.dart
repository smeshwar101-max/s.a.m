import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() => runApp(const SamEnergyApp());

class SamEnergyApp extends StatelessWidget {
  const SamEnergyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حاسبه المنظومة الشمسية سام انرجي | Sam Energy V8.54 Testsadek',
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
  final String subTitle;
  final String desc;
  final String icon;
  final double multiplier;
  const StoreInfo({
    required this.name,
    required this.subTitle,
    required this.desc,
    required this.icon,
    required this.multiplier,
  });
}

class HomeApplianceRow {
  String name;
  String icon;
  double watts;
  int qty;
  double dayHours;
  double nightHours;
  String? presetId;

  HomeApplianceRow({
    required this.name,
    required this.icon,
    required this.watts,
    required this.qty,
    required this.dayHours,
    required this.nightHours,
    this.presetId,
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
  int calcPvCableMm2 = 6;
  int calcPvDistM = 15;
  int calcBatCableMm2 = 35;
  int calcBatDistM = 5;

  String selectedPanelBrand = 'تارينا';
  String selectedBatteryBrand = 'ليثيوم';
  String selectedInverterBrand = 'Deye';
  String selectedPumpBrand = 'تركي';
  String selectedImpellerBrand = 'تركي';
  String selectedCableBrand = 'اسباني';

  bool isGuest = true;
  String activeAccount = 'guest';
  String activeRole = 'user';
  double installRatePct = 12.0;

  static const List<StoreInfo> stores = [
    StoreInfo(
      name: 'متجر سام انرجي (Sam Energy)',
      subTitle: 'Sam Energy Store',
      desc: 'ألواح شمسية • إنفرترات • بطاريات • غطاسات',
      icon: '☀️',
      multiplier: 1.00,
    ),
    StoreInfo(
      name: 'متجر البكري للطاقة الشمسية',
      subTitle: 'Al-Bakri Solar',
      desc: 'منظومات منزلية وتجارية ومستلزمات طاقة شمسية',
      icon: '🔋',
      multiplier: 1.03,
    ),
    StoreInfo(
      name: 'متجر الحجاجي للطاقة الشمسية',
      subTitle: 'Al-Hajjaji Solar',
      desc: 'ألواح شمسية وعواكس وبطاريات وحلول طاقة',
      icon: '⚡',
      multiplier: 0.98,
    ),
    StoreInfo(
      name: 'متجر المقبلي للطاقة الشمسية',
      subTitle: 'Al-Muqbali Solar',
      desc: 'تجهيزات الطاقة الشمسية والغطاسات والمضخات',
      icon: '💧',
      multiplier: 1.02,
    ),
    StoreInfo(
      name: 'الراعبي للطاقة الشمسية (Al-Raebi For Solar Energy)',
      subTitle: 'Al-Raebi For Solar Energy',
      desc: 'أنظمة ومعدات وحلول الطاقة الشمسية',
      icon: '🌞',
      multiplier: 1.04,
    ),
    StoreInfo(
      name: 'ملك الطاقة - حمود جرمان وأخوانة (GEN GARMAN)',
      subTitle: 'GEN GARMAN Solar',
      desc: 'لأنظمة ومضخات الطاقة الشمسية',
      icon: '🏭',
      multiplier: 1.01,
    ),
    StoreInfo(
      name: 'مؤسسة الحمزي التجارية',
      subTitle: 'Al-Hamzi Trading',
      desc: 'خبرة وتجهيزات تجارية وهندسية',
      icon: '🔌',
      multiplier: 0.99,
    ),
    StoreInfo(
      name: 'أكتس لأنظمة الطاقة وحلولها (ACTES)',
      subTitle: 'ACTES Solar Solutions',
      desc: 'أنظمة الطاقة وحلولها المتكاملة',
      icon: '🛡️',
      multiplier: 1.05,
    ),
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
    final double panelUnit = ((calcPanelWatts * 0.145) * mult * 100).round() / 100;

    if (lastStudyKind == 'pump') {
      final double pumpUnit = ((calcPumpKw * 240.0) * mult * 100).round() / 100;
      final double impUnit = ((calcImpellers * 65.0) * mult * 100).round() / 100;
      final double cableUnit = (6.5 * mult * 100).round() / 100;
      invoiceItems.addAll([
        InvoiceLineItem(
          name: 'ألواح شمسية (${calcPanelWatts}W) — $selectedPanelBrand',
          qty: calcPanelsCount,
          unitPrice: panelUnit,
        ),
        InvoiceLineItem(
          name: 'غطاس وعاكس ضخ (${calcPumpKw.toStringAsFixed(1)} kW) — $selectedPumpBrand ($selectedInverterBrand)',
          qty: 1,
          unitPrice: pumpUnit,
        ),
        InvoiceLineItem(
          name: 'مراوح الغطاس ($calcImpellers مراوح) — $selectedImpellerBrand',
          qty: 1,
          unitPrice: impUnit,
        ),
        InvoiceLineItem(
          name: 'كابل غطاس $calcCableMm2 mm² — $selectedCableBrand',
          qty: calcCableMeters.clamp(1, 9999),
          unitPrice: cableUnit,
        ),
      ]);
    } else if (lastStudyKind == 'factory') {
      final double invUnit = ((calcInverterKva * 95.0) * mult * 100).round() / 100;
      final double cableUnit = (8.0 * mult * 100).round() / 100;
      invoiceItems.addAll([
        InvoiceLineItem(
          name: 'ألواح شمسية (${calcPanelWatts}W) — $selectedPanelBrand',
          qty: calcPanelsCount,
          unitPrice: panelUnit,
        ),
        InvoiceLineItem(
          name: 'إنفرتر صناعي ($calcInverterKva kVA) — $selectedInverterBrand',
          qty: 1,
          unitPrice: invUnit,
        ),
        InvoiceLineItem(
          name: 'كابل تغذية $calcCableMm2 mm² — $selectedCableBrand',
          qty: calcCableMeters.clamp(1, 9999),
          unitPrice: cableUnit,
        ),
      ]);
    } else {
      final double invUnit = ((calcInverterKva * 95.0) * mult * 100).round() / 100;
      final double batUnit = (750.0 * mult * 100).round() / 100;
      invoiceItems.addAll([
        InvoiceLineItem(
          name: 'ألواح شمسية (${calcPanelWatts}W) — $selectedPanelBrand',
          qty: calcPanelsCount,
          unitPrice: panelUnit,
        ),
        InvoiceLineItem(
          name: 'إنفرتر ($calcInverterKva kVA) — $selectedInverterBrand',
          qty: 1,
          unitPrice: invUnit,
        ),
        InvoiceLineItem(
          name: 'بطارية (${calcBatteryKwhEach.toStringAsFixed(2)} kWh) — $selectedBatteryBrand',
          qty: calcBatteriesCount.clamp(1, 99),
          unitPrice: batUnit,
        ),
      ]);
    }

    if (lastWithGrounding) {
      invoiceItems.add(
        InvoiceLineItem(
          name: 'منظومة التاريض ( الصواعق )',
          qty: 1,
          unitPrice: (140.0 * mult * 100).round() / 100,
        ),
      );
    }
  }
}

class SamBrandLogo extends StatelessWidget {
  final double size;
  const SamBrandLogo({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 0.94,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD5E6E0), width: 1.5),
        boxShadow: const [BoxShadow(color: Color(0x1A0D3B46), blurRadius: 10, offset: Offset(0, 3))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wb_sunny_rounded, color: const Color(0xFFF7B71D), size: size * 0.36),
          Text(
            'Sam Energy',
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: TextStyle(fontSize: size * 0.14, fontWeight: FontWeight.w900, color: const Color(0xFF0D3B46), height: 1.1),
          ),
          Text(
            'سام انرجي',
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: TextStyle(fontSize: size * 0.13, fontWeight: FontWeight.w800, color: const Color(0xFF2E8B57), height: 1.1),
          ),
        ],
      ),
    );
  }
}

class SamPickerOption {
  final String value;
  final String label;
  const SamPickerOption({required this.value, required this.label});
}

class InstantCloseDropdownField extends StatelessWidget {
  final String label;
  final String hintText;
  final String? value;
  final List<SamPickerOption> options;
  final ValueChanged<String?> onChanged;
  final bool isRequired;
  final bool hasError;

  const InstantCloseDropdownField({
    super.key,
    required this.label,
    required this.hintText,
    required this.value,
    required this.options,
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
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0D3B46)),
                      ),
                    ),
                    IconButton(onPressed: () => Navigator.of(sheetCtx).pop(), icon: const Icon(Icons.close)),
                  ],
                ),
                const Divider(),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetCtx).size.height * 0.55),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: options.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (ctx, idx) {
                      final opt = options[idx];
                      final isSelected = opt.value == value;
                      return ListTile(
                        selected: isSelected,
                        selectedTileColor: const Color(0xFFEAF7F0),
                        title: Text(
                          opt.label,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                            color: const Color(0xFF132A31),
                            fontSize: 14.5,
                          ),
                        ),
                        trailing: isSelected ? const Icon(Icons.check_circle, color: Color(0xFF2E8B57)) : null,
                        onTap: () => Navigator.of(sheetCtx).pop(opt.value),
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
      for (final opt in options) {
        if (opt.value == value) {
          displayText = opt.label;
          break;
        }
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label.isNotEmpty)
          Row(
            children: [
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46)),
                ),
              ),
              if (isRequired) const Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900)),
            ],
          ),
        if (label.isNotEmpty) const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _openPickerSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: hasError ? const Color(0x24DC2626) : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: hasError ? Colors.red : (value != null ? const Color(0xFF2E8B57) : const Color(0xFFD2DFE3)),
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
                      fontWeight: value == null ? FontWeight.w600 : FontWeight.w800,
                      color: value == null ? const Color(0xFF64748B) : const Color(0xFF132A31),
                    ),
                  ),
                ),
                const Text('▼', style: TextStyle(fontSize: 11, color: Color(0xFF0D3B46))),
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
  const BottomScreenActionsBar({
    super.key,
    required this.onBack,
    this.onSaveStudy,
    this.saveLabel = '💾 حفظ الدراسة',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300, width: 1.5)),
        boxShadow: const [BoxShadow(color: Color(0x1A0D3B46), blurRadius: 12, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: onBack,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF0D3B46),
                  side: const BorderSide(color: Color(0xFF0D3B46), width: 1.5),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                ),
                child: const Text('🔙 رجوع', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
            if (onSaveStudy != null) ...[
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onSaveStudy,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E8B57),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                  ),
                  child: Text(saveLabel, style: const TextStyle(fontWeight: FontWeight.w800)),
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
  final _accCtrl = TextEditingController(text: 'Sadekmushwar@gmail.com');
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
    final fnCtrl = TextEditingController();
    final lnCtrl = TextEditingController();
    final emCtrl = TextEditingController();
    final phCtrl = TextEditingController();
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
              const Text('إنشاء حساب جديد — سام انرجي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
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
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('يرجى تعبئة الاسم الاول واللقب والايميل ورقم الهاتف بشكل صحيح.')),
                    );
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
    final mailCtrl = TextEditingController(text: _accCtrl.text.trim());
    final codeCtrl = TextEditingController();
    final newPwdCtrl = TextEditingController();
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
                TextField(controller: mailCtrl, decoration: _inputDeco('أدخل البريد الإلكتروني لإرسال OTP *')),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    if (!mailCtrl.text.contains('@')) return;
                    generatedOtp = (100000 + (DateTime.now().millisecondsSinceEpoch % 900000)).toString();
                    setSheet(() => sent = true);
                    ScaffoldMessenger.of(sCtx).showSnackBar(SnackBar(content: Text('تم إرسال OTP: $generatedOtp')));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white),
                  child: const Text('📧 إرسال رمز OTP إلى الإيميل'),
                ),
                if (sent) ...[
                  const SizedBox(height: 8),
                  TextField(controller: codeCtrl, decoration: _inputDeco('أدخل رمز OTP المرسل إلى الإيميل')),
                  const SizedBox(height: 8),
                  TextField(controller: newPwdCtrl, obscureText: true, decoration: _inputDeco('أدخل كلمة السر الجديدة')),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      if (codeCtrl.text.trim() != generatedOtp || newPwdCtrl.text.length < 4) return;
                      _passCtrl.text = newPwdCtrl.text;
                      Navigator.of(sCtx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم تحديث كلمة السر عبر OTP بنجاح.')));
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E8B57), foregroundColor: Colors.white),
                    child: const Text('✓ تأكيد OTP وتحديث كلمة السر'),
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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 20, 14, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFD2DFE3), width: 1.5),
                boxShadow: const [BoxShadow(color: Color(0x140D3B46), blurRadius: 24, offset: Offset(0, 8))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 74,
                    height: 74,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D3B46),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFF5B014), width: 2),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('☀', style: TextStyle(fontSize: 25, color: Color(0xFFF7B71D), height: 1.1)),
                        Text('SAM', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: Colors.white)),
                      ],
                    ),
                  ),
                  const Text('حاسبه المنظومة الشمسية سام انرجي', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                  const SizedBox(height: 2),
                  const Text('Sam Energy • V8.54 Test', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF2E8B57))),
                  const SizedBox(height: 16),
                  TextField(controller: _accCtrl, decoration: _inputDeco('البريد الإلكتروني / رمز المستخدم')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: _passCtrl, obscureText: _obscure, decoration: _inputDeco('كلمة السر'))),
                      const SizedBox(width: 6),
                      OutlinedButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12)),
                        child: const Text('👁'),
                      ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _openOtpSheet,
                      child: const Text('نسيت كلمة السر ؟', style: TextStyle(color: Color(0xFF145363), fontWeight: FontWeight.w800)),
                    ),
                  ),
                  if (_err != null) ...[
                    Text(_err!, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700, fontSize: 13)),
                    const SizedBox(height: 8),
                  ],
                  ElevatedButton(
                    onPressed: () {
                      if (_accCtrl.text.trim().isEmpty || _passCtrl.text.isEmpty) {
                        setState(() => _err = 'يرجى إدخال البريد الإلكتروني / رمز المستخدم وكلمة السر.');
                        return;
                      }
                      _enterMenu(guest: false, account: _accCtrl.text.trim());
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D3B46),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11), side: const BorderSide(color: Color(0xFFF5B014), width: 1.5)),
                    ),
                    child: const Text('تسجيل الدخول', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 9),
                  ElevatedButton(
                    onPressed: () => _enterMenu(guest: true, account: 'guest'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E8B57),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                    ),
                    child: const Text('دخول ك زائر', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 9),
                  OutlinedButton(
                    onPressed: _openRegisterSheet,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0D3B46),
                      side: const BorderSide(color: Color(0xFF0D3B46), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                    ),
                    child: const Column(
                      children: [
                        Text('انشاء حساب', style: TextStyle(fontWeight: FontWeight.w800)),
                        Text('لا املك حساب', style: TextStyle(fontSize: 11.5, color: Colors.black54)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SamHomeMenuScreen extends StatelessWidget {
  const SamHomeMenuScreen({super.key});

  void _go(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final st = SamAppState.instance;
    final tiles = [
      ('🏠', 'المنظومة المنزلية', true, () => _go(context, const HomeSolarScreen())),
      ('🏭', 'المصانع والورش', false, () => _go(context, const FactorySolarScreen())),
      ('💧', 'الغطاسات ورفع المياه', false, () => _go(context, const WaterPumpScreen())),
      ('🏪', 'متاجر المنظومات الشمسية', false, () => _go(context, const SamStoreScreen())),
      ('📂', 'سجل الدراسات', false, () => _go(context, const StudiesHistoryScreen())),
      ('📘', 'تعليمات', false, () => _go(context, const SamInstructionsScreen())),
    ];

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFFFFFFFF), Color(0xFFF2F8F5), Color(0xFFFEFAF0)],
              ),
              border: Border(bottom: BorderSide(color: Color(0xFFD5E6E0), width: 2)),
            ),
            child: SafeArea(
              bottom: false,
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      children: [
                        Text(
                          'حاسبه المنظومة الشمسية سام انرجي',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46)),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Sam Energy • V8.54 Test',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: Color(0xFF2E8B57)),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'المنظومات الشمسية • الغطاسات ورفع المياه • المتجر الذكي • تعليمات وإرشادات',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF586F76)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const SamBrandLogo(size: 72),
                ],
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD2DFE3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    st.isGuest ? 'الدخول الحالي: زائر (user)' : 'الحساب: ${st.activeAccount} (${st.activeRole})',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46)),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SamAuthGateScreen())),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0D3B46),
                    side: const BorderSide(color: Color(0xFF0D3B46), width: 1.5),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  ),
                  child: const Text('تغيير الحساب', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tiles.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
              ),
              itemBuilder: (ctx, i) {
                final t = tiles[i];
                final isHi = t.$3;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: t.$4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
                    decoration: BoxDecoration(
                      gradient: isHi
                          ? const LinearGradient(colors: [Color(0xFF0D3B46), Color(0xFF145363)])
                          : null,
                      color: isHi ? null : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isHi ? const Color(0xFFF5B014) : const Color(0xFFD5E3DF),
                        width: 1.5,
                      ),
                      boxShadow: const [BoxShadow(color: Color(0x0D0D3B46), blurRadius: 12, offset: Offset(0, 4))],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(t.$1, style: const TextStyle(fontSize: 30)),
                        const SizedBox(height: 8),
                        Text(
                          t.$2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: isHi ? Colors.white : const Color(0xFF132A31),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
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
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SamAuthGateScreen()));
              },
              child: const Text('تسجيل الدخول', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SamAuthGateScreen()));
              },
              child: const Text('لا املك حساب انشاء حساب جديد', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF2E8B57))),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('إغلاق الرسالة', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
    return;
  }

  final st = SamAppState.instance;
  final phoneCtrl = TextEditingController(text: st.lastClientPhone);
  final noteCtrl = TextEditingController(text: st.lastNote);
  String chosenStore = st.lastStoreName;
  String installOpt = st.lastWithInstall ? 'with_install' : 'without_install';
  String groundOpt = st.lastWithGrounding ? 'with_grounding' : 'without_grounding';
  String panelBrand = st.selectedPanelBrand;
  String batBrand = st.selectedBatteryBrand;
  String invBrand = st.selectedInverterBrand;
  String pumpBrand = st.selectedPumpBrand;
  String impBrand = st.selectedImpellerBrand;
  String cableBrand = st.selectedCableBrand;
  final kind = st.lastStudyKind;
  final isAluminum = st.lastCableMetal == 'aluminum';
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
                const Text('📤 فاتورة عرض السعر', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                const SizedBox(height: 8),
                if (st.lastStudySummary.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(color: const Color(0xFFEAF7F0), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFF2E8B57))),
                    child: Text('الدراسة: ${st.lastStudySummary}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF0D3B46))),
                  ),
                TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: _inputDeco('رقم هاتف التواصل *')),
                const SizedBox(height: 10),
                InstantCloseDropdownField(
                  label: 'اختر المتجر',
                  hintText: '-- اختر المتجر --',
                  value: chosenStore,
                  options: SamAppState.stores.map((s) => SamPickerOption(value: s.name, label: '${s.icon} ${s.name}')).toList(),
                  onChanged: (v) => setSheet(() => chosenStore = v ?? chosenStore),
                ),
                const SizedBox(height: 10),
                _sectionCard(
                  title: '🏷️ ماركة المنظومة',
                  children: [
                    InstantCloseDropdownField(
                      label: kind == 'home' ? 'ماركة الألواح' : 'ماركة الألواح الشمسية',
                      hintText: '-- اختر --',
                      value: panelBrand,
                      options: const [
                        SamPickerOption(value: 'تارينا', label: 'تارينا'),
                        SamPickerOption(value: 'جينكو', label: 'جينكو'),
                        SamPickerOption(value: 'جي اي', label: 'جي اي'),
                      ],
                      onChanged: (v) => setSheet(() => panelBrand = v ?? panelBrand),
                    ),
                    if (kind == 'home') ...[
                      const SizedBox(height: 8),
                      InstantCloseDropdownField(
                        label: 'ماركة البطارية',
                        hintText: '-- اختر --',
                        value: batBrand,
                        options: const [
                          SamPickerOption(value: 'ليثيوم', label: 'ليثيوم'),
                          SamPickerOption(value: 'جيل', label: 'جيل'),
                          SamPickerOption(value: 'اسيت', label: 'اسيت'),
                        ],
                        onChanged: (v) => setSheet(() => batBrand = v ?? batBrand),
                      ),
                    ],
                    const SizedBox(height: 8),
                    InstantCloseDropdownField(
                      label: 'ماركة الانفرتر',
                      hintText: '-- اختر --',
                      value: invBrand,
                      options: invChoices.map((b) => SamPickerOption(value: b, label: b)).toList(),
                      onChanged: (v) => setSheet(() => invBrand = v ?? invBrand),
                    ),
                    if (kind == 'pump') ...[
                      const SizedBox(height: 8),
                      InstantCloseDropdownField(
                        label: 'ماركة الغطاس',
                        hintText: '-- اختر --',
                        value: pumpBrand,
                        options: const [
                          SamPickerOption(value: 'اسباني', label: 'اسباني'),
                          SamPickerOption(value: 'تركي', label: 'تركي'),
                          SamPickerOption(value: 'هندي', label: 'هندي'),
                          SamPickerOption(value: 'صيني', label: 'صيني'),
                        ],
                        onChanged: (v) => setSheet(() => pumpBrand = v ?? pumpBrand),
                      ),
                      const SizedBox(height: 8),
                      InstantCloseDropdownField(
                        label: 'ماركة المراوح',
                        hintText: '-- اختر --',
                        value: impBrand,
                        options: const [
                          SamPickerOption(value: 'اسباني', label: 'اسباني'),
                          SamPickerOption(value: 'تركي', label: 'تركي'),
                          SamPickerOption(value: 'هندي', label: 'هندي'),
                          SamPickerOption(value: 'صيني', label: 'صيني'),
                        ],
                        onChanged: (v) => setSheet(() => impBrand = v ?? impBrand),
                      ),
                    ],
                    const SizedBox(height: 8),
                    InstantCloseDropdownField(
                      label: 'ماركة الاسلاك',
                      hintText: '-- اختر --',
                      value: cableBrand,
                      options: cableChoices.map((c) => SamPickerOption(value: c, label: c)).toList(),
                      onChanged: (v) => setSheet(() => cableBrand = v ?? cableBrand),
                    ),
                  ],
                ),
                InstantCloseDropdownField(
                  label: 'خيار التركيب',
                  hintText: '-- اختر --',
                  value: installOpt,
                  options: const [
                    SamPickerOption(value: 'with_install', label: 'مع التركيب (+12%)'),
                    SamPickerOption(value: 'without_install', label: 'بدون تركيب'),
                  ],
                  onChanged: (v) => setSheet(() => installOpt = v ?? installOpt),
                ),
                const SizedBox(height: 10),
                InstantCloseDropdownField(
                  label: 'خيار منظومة التاريض ( الصواعق )',
                  hintText: '-- اختر --',
                  value: groundOpt,
                  options: const [
                    SamPickerOption(value: 'with_grounding', label: 'مع منظومة التاريض ( الصواعق )'),
                    SamPickerOption(value: 'without_grounding', label: 'بدون منظومة التاريض ( الصواعق )'),
                  ],
                  onChanged: (v) => setSheet(() => groundOpt = v ?? groundOpt),
                ),
                const SizedBox(height: 10),
                TextField(controller: noteCtrl, maxLines: 2, decoration: _inputDeco('ملاحظة')),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (phoneCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(sCtx).showSnackBar(
                        const SnackBar(content: Text('يوجد حقول لم يتم تعبئته — تعبئة الحقل مطلوب')),
                      );
                      return;
                    }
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5B014),
                    foregroundColor: const Color(0xFF111111),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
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

class HomeSolarScreen extends StatefulWidget {
  const HomeSolarScreen({super.key});
  @override
  State<HomeSolarScreen> createState() => _HomeSolarScreenState();
}

class _HomeSolarScreenState extends State<HomeSolarScreen> {
  String? _psh, _bat, _volt, _panelW, _pvMetal, _batMetal;
  final _pvDistCtrl = TextEditingController();
  final _batDistCtrl = TextEditingController();

  static const List> _presetDefs = [
    {'id': 'led', 'name': 'إنارة LED منزلية (مجموعة)', 'icon': '💡', 'w': 120.0, 'day': 2.0, 'night': 6.0},
    {'id': 'tv', 'name': 'شاشة تلفزيون 43 بوصة + ريسيفر', 'icon': '📺', 'w': 110.0, 'day': 3.0, 'night': 5.0},
    {'id': 'fridge', 'name': 'ثلاجة منزلية انفرتر', 'icon': '🧊', 'w': 150.0, 'day': 10.0, 'night': 10.0},
    {'id': 'ac', 'name': 'مكيف انفرتر 1.5 طن', 'icon': '❄️', 'w': 1200.0, 'day': 5.0, 'night': 3.0},
  ];

  final List<HomeApplianceRow> _rows = [];
  bool _hasError = false;
  Map<String, dynamic>? _calcRes;

  void _togglePreset(String id, bool checked) {
    setState(() {
      if (checked) {
        if (!_rows.any((r) => r.presetId == id)) {
          final p = _presetDefs.firstWhere((x) => x['id'] == id);
          _rows.add(HomeApplianceRow(
            name: p['name'] as String,
            icon: p['icon'] as String,
            watts: p['w'] as double,
            qty: 1,
            dayHours: p['day'] as double,
            nightHours: p['night'] as double,
            presetId: id,
          ));
        }
      } else {
        _rows.removeWhere((r) => r.presetId == id);
      }
    });
  }

  void _addCustomDevice() {
    setState(() {
      _rows.add(HomeApplianceRow(
        name: 'جهاز كهربائي جديد',
        icon: '🔌',
        watts: 100.0,
        qty: 1,
        dayHours: 2.0,
        nightHours: 2.0,
      ));
    });
  }

  int _sizeCable(double amps, double dist, double volt, String metal, double dropPct) {
    const sizes = [2.5, 4.0, 6.0, 10.0, 16.0, 25.0, 35.0, 50.0, 70.0, 95.0, 120.0, 150.0, 185.0, 240.0];
    final rho = metal == 'copper' ? 0.0175 : 0.0283;
    final exact = (2.0 * dist * amps * rho) / ((volt * (dropPct / 100.0)).clamp(0.1, 9999.0));
    for (final s in sizes) {
      if (s >= exact) return s.toInt();
    }
    return 240;
  }

  void _calc() {
    final pvD = double.tryParse(_pvDistCtrl.text.trim());
    final batD = double.tryParse(_batDistCtrl.text.trim());
    if (_psh == null ||
        _bat == null ||
        _volt == null ||
        _panelW == null ||
        _pvMetal == null ||
        _batMetal == null ||
        pvD == null ||
        pvD <= 0 ||
        batD == null ||
        batD <= 0 ||
        _rows.isEmpty) {
      setState(() => _hasError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يوجد حقول لم يتم تعبئته')),
      );
      return;
    }

    setState(() => _hasError = false);
    final psh = double.parse(_psh!);
    final panelW = double.parse(_panelW!);
    final voltChoice = _volt!;
    final pvMetal = _pvMetal!;
    final batMetal = _batMetal!;

    double dayWh = 0, nightWh = 0, peakW = 0;
    for (final r in _rows) {
      dayWh += r.watts * r.qty * r.dayHours;
      nightWh += r.watts * r.qty * r.nightHours;
      peakW += r.watts * r.qty;
    }

    final panelsCount = math.max(1, ((((dayWh + nightWh) / psh) * 1.25) / panelW).ceil());
    final invKva = math.max(1, (((peakW * 1.3) / 1000.0) * 2).ceil() / 2);
    final sysVolt = voltChoice == 'auto' ? (invKva >= 5 ? 48 : (invKva >= 2 ? 24 : 12)) : int.parse(voltChoice);
    final isLi = _bat == 'lithium';
    final reqBatKwh = nightWh / (1000.0 * (isLi ? 0.85 : 0.50) * 0.92);
    final pvCab = _sizeCable((panelsCount * panelW) / (sysVolt == 48 ? 120.0 : 60.0), pvD, sysVolt == 48 ? 120.0 : 60.0, pvMetal, 2.0);
    final batCab = _sizeCable((invKva * 1000.0) / sysVolt, batD, sysVolt.toDouble(), batMetal, 1.5);

    final st = SamAppState.instance;
    st.lastStudyKind = 'home';
    st.lastCableMetal = pvMetal;
    st.calcPanelsCount = panelsCount;
    st.calcPanelWatts = panelW.toInt();
    st.calcInverterKva = invKva.ceil();
    st.calcBatteryKwhEach = ((reqBatKwh * 100).round()) / 100;
    st.calcBatteriesCount = 1;
    st.calcPvCableMm2 = pvCab;
    st.calcPvDistM = pvD.round();
    st.calcBatCableMm2 = batCab;
    st.calcBatDistM = batD.round();

    final summary =
        'منزلية: $panelsCount لوح (${panelW.toInt()}W) | إنفرتر ${invKva.toStringAsFixed(invKva % 1 == 0 ? 0 : 1)} kVA (${sysVolt}V) | بطاريات ${reqBatKwh.toStringAsFixed(2)} kWh | كابل PV $pvCab mm² | كابل بطاريات $batCab mm²';
    st.lastStudySummary = summary;

    setState(() {
      _calcRes = {
        'panelsCount': panelsCount,
        'panelW': panelW.toInt(),
        'invKva': invKva,
        'sysVolt': sysVolt,
        'reqBatKwh': reqBatKwh,
        'batTypeLabel': isLi ? 'ليثيوم' : 'أنبوبية/جل',
        'pvCab': pvCab,
        'pvDist': pvD,
        'batCab': batCab,
        'batDist': batD,
        'summary': summary,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('🏠 المنظومة المنزلية', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      ),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
        onSaveStudy: () {
          if (_calcRes == null) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى إجراء الحساب أولاً قبل حفظ الدراسة.')));
            return;
          }
          SamAppState.instance.addStudy('منزلية', 'دراسة منظومة منزلية', _calcRes!['summary'] as String);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم حفظ الدراسة بنجاح في «سجل الدراسات».')));
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _sectionCard(
            title: '1. إعدادات البطاريات وفولتية النظام والكابلات (المنزلي)',
            children: [
              InstantCloseDropdownField(
                label: 'ساعات الذروة الشمسية (PSH)',
                hintText: '-- اختر ساعات الذروة الشمسية (PSH) --',
                value: _psh,
                hasError: _hasError && _psh == null,
                options: const [
                  SamPickerOption(value: '5.0', label: '5.0 ساعات ذروة شمسية'),
                  SamPickerOption(value: '5.5', label: '5.5 ساعات ذروة شمسية'),
                  SamPickerOption(value: '6.0', label: '6.0 ساعات ذروة شمسية'),
                  SamPickerOption(value: '6.5', label: '6.5 ساعات ذروة شمسية'),
                ],
                onChanged: (v) => setState(() => _psh = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'نوع البطارية',
                hintText: '-- اختر نوع البطارية --',
                value: _bat,
                hasError: _hasError && _bat == null,
                options: const [
                  SamPickerOption(value: 'lithium', label: 'ليثيوم'),
                  SamPickerOption(value: 'gel', label: 'جيل'),
                  SamPickerOption(value: 'acid', label: 'اسيت'),
                ],
                onChanged: (v) => setState(() => _bat = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'فولتية النظام (System V)',
                hintText: '-- اختر فولتية النظام --',
                value: _volt,
                hasError: _hasError && _volt == null,
                options: const [
                  SamPickerOption(value: 'auto', label: 'تلقائي حسب حجم الإنفرتر (Auto)'),
                  SamPickerOption(value: '12', label: '12 فولت'),
                  SamPickerOption(value: '24', label: '24 فولت'),
                  SamPickerOption(value: '48', label: '48 فولت'),
                ],
                onChanged: (v) => setState(() => _volt = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'قدرة اللوح الشمسي الواحد',
                hintText: '-- اختر قدرة اللوح الشمسي --',
                value: _panelW,
                hasError: _hasError && _panelW == null,
                options: const [
                  SamPickerOption(value: '550', label: '550 واط'),
                  SamPickerOption(value: '585', label: '585 واط'),
                  SamPickerOption(value: '650', label: '650 واط'),
                ],
                onChanged: (v) => setState(() => _panelW = v),
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Flexible(child: Text('مسافة الألواح للإنفرتر (متر) ونوع الكابل', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46)))),
                  Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 11,
                    child: TextField(
                      controller: _pvDistCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDeco('المسافة (متر)', err: _hasError && (double.tryParse(_pvDistCtrl.text.trim()) ?? 0) <= 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 10,
                    child: InstantCloseDropdownField(
                      label: '',
                      hintText: '-- نوع الكابل --',
                      value: _pvMetal,
                      isRequired: false,
                      hasError: _hasError && _pvMetal == null,
                      options: const [
                        SamPickerOption(value: 'copper', label: 'نحاس (Copper)'),
                        SamPickerOption(value: 'aluminum', label: 'ألمنيوم (Aluminum)'),
                      ],
                      onChanged: (v) => setState(() => _pvMetal = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Flexible(child: Text('مسافة البطاريات للإنفرتر (متر) ونوع الكابل', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46)))),
                  Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 11,
                    child: TextField(
                      controller: _batDistCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDeco('المسافة (متر)', err: _hasError && (double.tryParse(_batDistCtrl.text.trim()) ?? 0) <= 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 10,
                    child: InstantCloseDropdownField(
                      label: '',
                      hintText: '-- نوع الكابل --',
                      value: _batMetal,
                      isRequired: false,
                      hasError: _hasError && _batMetal == null,
                      options: const [
                        SamPickerOption(value: 'copper', label: 'نحاس (Copper)'),
                        SamPickerOption(value: 'aluminum', label: 'ألمنيوم (Aluminum)'),
                      ],
                      onChanged: (v) => setState(() => _batMetal = v),
                    ),
                  ),
                ],
              ),
            ],
          ),
          _sectionCard(
            title: '2. قائمة الأجهزة المنزلية *',
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F9F8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _hasError && _rows.isEmpty ? Colors.red : const Color(0xFFCFE2DC), width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(
                          child: Text('حدد الأجهزة المطلوب إضافتها من القائمة:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0D3B46))),
                        ),
                        ElevatedButton(
                          onPressed: _addCustomDevice,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF5B014),
                            foregroundColor: const Color(0xFF111111),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                          child: const Text('+ إضافة جهاز جديد آخر', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _presetDefs.map((p) {
                        final id = p['id'] as String;
                        final isChecked = _rows.any((r) => r.presetId == id);
                        return FilterChip(
                          selected: isChecked,
                          selectedColor: const Color(0xFFEAF7F0),
                          checkmarkColor: const Color(0xFF2E8B57),
                          label: Text('${p['icon']} ${p['name']} (${(p['w'] as double).toInt()}W)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          onSelected: (val) => _togglePreset(id, val),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(_rows.length, (i) {
                final r = _rows[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: const Color(0xFFFAFBFD), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFD2DFE3))),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Text(r.icon, style: const TextStyle(fontSize: 18)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextFormField(
                              initialValue: r.name,
                              onChanged: (v) => r.name = v,
                              decoration: _inputDeco('الجهاز المختار'),
                            ),
                          ),
                          IconButton(
                            onPressed: () => setState(() => _rows.removeAt(i)),
                            icon: const Text('✕', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: r.watts.toInt().toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => r.watts = double.tryParse(v) ?? 0,
                              decoration: _inputDeco('القدرة (واط)'),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextFormField(
                              initialValue: r.qty.toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => r.qty = int.tryParse(v) ?? 1,
                              decoration: _inputDeco('العدد'),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextFormField(
                              initialValue: r.dayHours.toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => r.dayHours = double.tryParse(v) ?? 0,
                              decoration: _inputDeco('ساعات النهار'),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextFormField(
                              initialValue: r.nightHours.toString(),
                              keyboardType: TextInputType.number,
                              onChanged: (v) => r.nightHours = double.tryParse(v) ?? 0,
                              decoration: _inputDeco('ساعات الليل'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _calc,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D3B46),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                ),
                child: const Text('⚡ احسب المنظومة المنزلية', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              if (_calcRes != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFF1FAF5), Color(0xFFEDF7FA)]),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF96CFB8), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _kpiChip('الألواح', '${_calcRes!['panelsCount']} لوح', '${_calcRes!['panelW']}W'),
                          _kpiChip('الإنفرتر', '${_calcRes!['invKva']} kVA', '${_calcRes!['sysVolt']}V'),
                          _kpiChip('البطاريات', '${(_calcRes!['reqBatKwh'] as double).toStringAsFixed(2)} kWh', _calcRes!['batTypeLabel'] as String),
                          _kpiChip('كابل الألواح', '${_calcRes!['pvCab']} mm²', '${_calcRes!['pvDist']} م'),
                          _kpiChip('كابل البطاريات', '${_calcRes!['batCab']} mm²', '${_calcRes!['batDist']} م'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => showQuoteOrGuestPrompt(
                          context,
                          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SamStoreScreen(openInvoiceDirectly: true))),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF5B014),
                          foregroundColor: const Color(0xFF111111),
                        ),
                        child: const Text('🧾 فاتورة عرض السعر', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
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
  final _distCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _hrsCtrl = TextEditingController();
  bool _hasError = false;
  Map<String, dynamic>? _res;

  int _sizeCable(double amps, double dist, double volt, String metal, double dropPct) {
    const sizes = [2.5, 4.0, 6.0, 10.0, 16.0, 25.0, 35.0, 50.0, 70.0, 95.0, 120.0, 150.0, 185.0, 240.0];
    final rho = metal == 'copper' ? 0.0175 : 0.0283;
    final exact = (2.0 * dist * amps * rho) / ((volt * (dropPct / 100.0)).clamp(0.1, 9999.0));
    for (final s in sizes) {
      if (s >= exact) return s.toInt();
    }
    return 240;
  }

  void _calc() {
    final dist = double.tryParse(_distCtrl.text.trim());
    final hp = double.tryParse(_hpCtrl.text.trim());
    final hrs = double.tryParse(_hrsCtrl.text.trim());
    if (_phase == null || _psh == null || _panelW == null || _metal == null || dist == null || dist <= 0 || hp == null || hp <= 0 || hrs == null || hrs <= 0) {
      setState(() => _hasError = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يوجد حقول لم يتم تعبئته')));
      return;
    }
    setState(() => _hasError = false);
    final psh = double.parse(_psh!);
    final panelW = double.parse(_panelW!);
    final kw = hp * 0.746;
    final kwhDay = kw * hrs;
    final panels = (((kwhDay / psh) * 1.22 * 1000.0) / panelW).ceil();
    final invKva = (kw * 1.4).ceil();
    final sysV = _phase == '3' ? 380 : 220;
    final cabMm2 = _sizeCable((invKva * 1000.0) / (_phase == '3' ? (1.732 * sysV) : sysV), dist, sysV.toDouble(), _metal!, 3.0);

    final st = SamAppState.instance;
    st.lastStudyKind = 'factory';
    st.lastCableMetal = _metal!;
    st.calcPanelsCount = panels;
    st.calcPanelWatts = panelW.toInt();
    st.calcInverterKva = invKva;
    st.calcCableMm2 = cabMm2;
    st.calcCableMeters = dist.round();

    final summary = 'صناعية: إنفرتر $invKva kVA | $panels لوح (${panelW.toInt()}W) | كابل تغذية $cabMm2 mm² (${dist.round()} م)';
    st.lastStudySummary = summary;

    setState(() {
      _res = {
        'invKva': invKva,
        'sysV': sysV,
        'panels': panels,
        'panelW': panelW.toInt(),
        'cabMm2': cabMm2,
        'dist': dist.round(),
        'summary': summary,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('🏭 المصانع والورش', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      ),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
        onSaveStudy: () {
          if (_res == null) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى إجراء الحساب أولاً قبل حفظ الدراسة.')));
            return;
          }
          SamAppState.instance.addStudy('صناعية', 'دراسة مصنع / ورشة', _res!['summary'] as String);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم حفظ الدراسة بنجاح في «سجل الدراسات».')));
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _sectionCard(
            title: '1. إعدادات المنشأة الصناعية / الورشة',
            children: [
              InstantCloseDropdownField(
                label: 'نظام التغذية الكهربائية',
                hintText: '-- اختر النظام --',
                value: _phase,
                hasError: _hasError && _phase == null,
                options: const [
                  SamPickerOption(value: '3', label: 'ثلاثي الطور (3-Phase 380V)'),
                  SamPickerOption(value: '1', label: 'أحادي الطور (1-Phase 220V)'),
                ],
                onChanged: (v) => setState(() => _phase = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'ساعات الذروة الشمسية (PSH)',
                hintText: '-- اختر ساعات الذروة --',
                value: _psh,
                hasError: _hasError && _psh == null,
                options: const [
                  SamPickerOption(value: '5.5', label: '5.5 ساعات ذروة'),
                  SamPickerOption(value: '6.0', label: '6.0 ساعات ذروة'),
                  SamPickerOption(value: '6.5', label: '6.5 ساعات ذروة'),
                ],
                onChanged: (v) => setState(() => _psh = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'قدرة اللوح الشمسي',
                hintText: '-- اختر قدرة اللوح --',
                value: _panelW,
                hasError: _hasError && _panelW == null,
                options: const [
                  SamPickerOption(value: '550', label: '550 واط'),
                  SamPickerOption(value: '585', label: '585 واط'),
                  SamPickerOption(value: '650', label: '650 واط'),
                ],
                onChanged: (v) => setState(() => _panelW = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'نوع كابل التغذية',
                hintText: '-- اختر نوع الكابل --',
                value: _metal,
                hasError: _hasError && _metal == null,
                options: const [
                  SamPickerOption(value: 'copper', label: 'نحاس (Copper)'),
                  SamPickerOption(value: 'aluminum', label: 'ألمنيوم (Aluminum)'),
                ],
                onChanged: (v) => setState(() => _metal = v),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _distCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDeco('مسافة الكابل (متر) *', err: _hasError && (double.tryParse(_distCtrl.text.trim()) ?? 0) <= 0),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _hpCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDeco('إجمالي قدرة المحركات (HP) *', err: _hasError && (double.tryParse(_hpCtrl.text.trim()) ?? 0) <= 0),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _hrsCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDeco('ساعات التشغيل اليومية *', err: _hasError && (double.tryParse(_hrsCtrl.text.trim()) ?? 0) <= 0),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _calc,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D3B46),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                ),
                child: const Text('🏭 احسب المنظومة الصناعية', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              if (_res != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFF1FAF5), Color(0xFFEDF7FA)]),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF96CFB8), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _kpiChip('الإنفرتر الصناعي', '${_res!['invKva']} kVA', '${_res!['sysV']}V'),
                          _kpiChip('الألواح', '${_res!['panels']} لوح', '${_res!['panelW']}W'),
                          _kpiChip('كابل التغذية', '${_res!['cabMm2']} mm²', '${_res!['dist']} م'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => showQuoteOrGuestPrompt(
                          context,
                          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SamStoreScreen(openInvoiceDirectly: true))),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF5B014),
                          foregroundColor: const Color(0xFF111111),
                        ),
                        child: const Text('🧾 فاتورة عرض السعر', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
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
  final _depthCtrl = TextEditingController();
  final _tankCtrl = TextEditingController();
  final _flowCtrl = TextEditingController();
  final _pipeLenCtrl = TextEditingController();
  final _cableDistCtrl = TextEditingController(text: '40');

  bool _showElevPanel = false;
  final _startLatCtrl = TextEditingController();
  final _startLonCtrl = TextEditingController();
  final _endLatCtrl = TextEditingController();
  final _endLonCtrl = TextEditingController();
  String _elevStatus = '';

  bool _hasError = false;
  Map<String, dynamic>? _res;

  void _applyAutoElevation() {
    final sLat = double.tryParse(_startLatCtrl.text.trim());
    final sLon = double.tryParse(_startLonCtrl.text.trim());
    final eLat = double.tryParse(_endLatCtrl.text.trim());
    final eLon = double.tryParse(_endLonCtrl.text.trim());
    if (sLat == null || sLon == null || eLat == null || eLon == null) {
      setState(() => _elevStatus = 'يرجى إدخال خطوط الطول والعرض لموقع البداية وموقع النهاية.');
      return;
    }
    const rEarth = 6371000.0;
    final dLat = (eLat - sLat) * math.pi / 180.0;
    final dLon = (eLon - sLon) * math.pi / 180.0;
    final a = math.pow(math.sin(dLat / 2.0), 2) +
        math.cos(sLat * math.pi / 180.0) * math.cos(eLat * math.pi / 180.0) * math.pow(math.sin(dLon / 2.0), 2);
    final horizDist = rEarth * 2.0 * math.atan2(math.sqrt(a), math.sqrt(1.0 - a));
    final deltaLatM = (eLat - sLat).abs() * 111320.0;
    final deltaLonM = (eLon - sLon).abs() * 111320.0 * math.cos(((sLat + eLat) / 2.0) * math.pi / 180.0);
    final calcElev = ((math.sqrt(deltaLatM * deltaLatM + deltaLonM * deltaLonM) * 0.08 + (horizDist > 0 ? 5.0 : 0.0)) * 10).round() / 10.0;
    _tankCtrl.text = calcElev.toString();
    setState(() {
      _elevStatus = '✓ تم احتساب الارتفاع ($calcElev متر) وتعبئة الحقل (المسافة الأفقية: ${horizDist.round()}م).';
    });
  }

  int _sizeCable(double amps, double dist, double volt, String metal, double dropPct) {
    const sizes = [2.5, 4.0, 6.0, 10.0, 16.0, 25.0, 35.0, 50.0, 70.0, 95.0, 120.0, 150.0, 185.0, 240.0];
    final rho = metal == 'copper' ? 0.0175 : 0.0283;
    final exact = (2.0 * dist * amps * rho) / ((volt * (dropPct / 100.0)).clamp(0.1, 9999.0));
    for (final s in sizes) {
      if (s >= exact) return s.toInt();
    }
    return 240;
  }

  void _calcPump() {
    final d = double.tryParse(_depthCtrl.text.trim());
    final t = double.tryParse(_tankCtrl.text.trim());
    final f = double.tryParse(_flowCtrl.text.trim());
    final pipeLen = double.tryParse(_pipeLenCtrl.text.trim());
    final cabDist = double.tryParse(_cableDistCtrl.text.trim()) ?? (d ?? 40.0);

    if (_pipeSize == null || _panelW == null || _metal == null || d == null || t == null || f == null || pipeLen == null) {
      setState(() => _hasError = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يوجد حقول لم يتم تعبئته')));
      return;
    }

    setState(() => _hasError = false);
    final pipe = _pipeSize!;
    final panelW = double.parse(_panelW!);
    final metal = _metal!;

    const pipeDiamMap = {'0.25': 0.010, '0.5': 0.015, '1': 0.025, '2': 0.050, '3': 0.080, '4': 0.100, '6': 0.150};
    final diamM = pipeDiamMap[pipe] ?? 0.050;
    final flowHr = (f * 60.0) / 1000.0;
    final qM3s = flowHr / 3600.0;
    final areaM2 = math.pi * math.pow(diamM / 2.0, 2);
    final vel = areaM2 > 0 ? (qM3s / areaM2) : 1.5;

    final totalRun = d + t + pipeLen;
    var friction = 0.016 * (totalRun / math.max(diamM, 0.008)) * (math.pow(vel, 2) / (2.0 * 9.81));
    final minFr = (pipeLen * 0.024) + ((d + t) * 0.012);
    if (friction < minFr) friction = minFr;

    final tdh = d + t + friction;
    final rawKw = (flowHr * tdh) / (367.0 * 0.62);
    const stdKw = [1.1, 1.5, 2.2, 3.0, 4.0, 5.5, 7.5, 9.2, 11.0, 15.0, 18.5, 22.0, 30.0, 37.0, 45.0];
    double pumpKw = 45.0;
    for (final k in stdKw) {
      if (k >= rawKw * 0.96) {
        pumpKw = k;
        break;
      }
    }
    final hpVal = (pumpKw / 0.746).toStringAsFixed(1);
    final isLargeFrame = (flowHr >= 10.0 || pumpKw >= 5.5 || (double.tryParse(pipe) ?? 0.0) >= 2.0);
    final pumpFrameLabel = isLargeFrame ? 'غطاس 6 إنش (أكبر من المراوح)' : 'غطاس 4 إنش (أكبر من المراوح)';
    final headPerImpeller = isLargeFrame ? 19.5 : 10.5;
    final impellers = math.max(1, (tdh / headPerImpeller).round());
    final impellerDesc = isLargeFrame
        ? '$impellers مراوح (مقاس 6" داخلي — أصغر من الغطاس)'
        : '$impellers مراوح (مقاس 4" داخلي — أصغر من الغطاس)';

    final panels = (((pumpKw * 1.35) * 1000.0) / panelW).ceil();
    final pV = pumpKw >= 3.0 ? 380 : 220;
    final cabMm2 = _sizeCable((pumpKw * 1000.0) / (pumpKw >= 3.0 ? (1.732 * pV) : pV), cabDist, pV.toDouble(), metal, 3.0);
    final metalAr = metal == 'copper' ? 'نحاس' : 'ألمنيوم';

    final st = SamAppState.instance;
    st.lastStudyKind = 'pump';
    st.lastCableMetal = metal;
    st.calcPanelsCount = panels;
    st.calcPanelWatts = panelW.toInt();
    st.calcPumpKw = pumpKw;
    st.calcImpellers = impellers;
    st.calcCableMm2 = cabMm2;
    st.calcCableMeters = cabDist.round();

    final summary =
        'الغطاس: ${pumpKw.toStringAsFixed(1)} كيلوواط ($hpVal HP) — $pumpFrameLabel | المراوح: $impellerDesc | الاحتكاك (طول ${pipeLen.round()} م): ${friction.toStringAsFixed(1)} م | TDH: ${tdh.toStringAsFixed(1)} م | كابل الغطاس ($metalAr • ${cabDist.round()} م): $cabMm2 mm² | الألواح: $panels لوح';
    st.lastStudySummary = summary;

    setState(() {
      _res = {
        'pumpKw': pumpKw,
        'hpVal': hpVal,
        'pumpFrameLabel': pumpFrameLabel,
        'impellers': impellers,
        'impellerDesc': impellerDesc,
        'friction': friction,
        'pipeLen': pipeLen.round(),
        'pipe': pipe,
        'metalAr': metalAr,
        'cabMm2': cabMm2,
        'cabDist': cabDist.round(),
        'tdh': tdh,
        'panels': panels,
        'panelW': panelW.toInt(),
        'summary': summary,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('💧 الغطاسات ورفع المياه', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      ),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
        onSaveStudy: () {
          if (_res == null) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى إجراء الحساب أولاً قبل حفظ الدراسة.')));
            return;
          }
          SamAppState.instance.addStudy('غطاس', 'دراسة غطاس ${_res!['pumpKw']}kW (${_res!['impellers']} مراوح)', _res!['summary'] as String);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم حفظ الدراسة بنجاح في «سجل الدراسات».')));
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _sectionCard(
            title: 'دراسة الغطاس والمنظومة الشمسية لرفع المياه',
            children: [
              TextField(
                controller: _depthCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDeco('العمق الديناميكي للماء في البئر (متر) *', err: _hasError && double.tryParse(_depthCtrl.text.trim()) == null),
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Flexible(child: Text('الارتفاع فوق سطح الأرض (متر)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46)))),
                  Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _tankCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDeco('مثال: 10', err: _hasError && double.tryParse(_tankCtrl.text.trim()) == null),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    onPressed: () => setState(() => _showElevPanel = !_showElevPanel),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: const Color(0xFF111111)),
                    child: const Text('📐 حساب الارتفاع الي', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              if (_showElevPanel) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F9F7),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF96CFB8), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('الحقل الأول: تحديد موقع البداية (خط العرض lat، خط الطول lon)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46))),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(child: TextField(controller: _startLatCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('خط العرض (Lat)'))),
                          const SizedBox(width: 6),
                          Expanded(child: TextField(controller: _startLonCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('خط الطول (Lon)'))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text('الحقل الثاني: النهاية — المكان المراد الرفع إليه (خط العرض lat، خط الطول lon)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46))),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(child: TextField(controller: _endLatCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('خط العرض (Lat)'))),
                          const SizedBox(width: 6),
                          Expanded(child: TextField(controller: _endLonCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('خط الطول (Lon)'))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _applyAutoElevation,
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white),
                              child: const Text('✓ احتساب وتعبئة الارتفاع (متر)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          ElevatedButton(
                            onPressed: () => setState(() => _showElevPanel = false),
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                            child: const Text('✕'),
                          ),
                        ],
                      ),
                      if (_elevStatus.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(_elevStatus, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46))),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _flowCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDeco('كمية الماء المطلوب رفعها في الدقيقة (لتر / دقيقة) *', err: _hasError && double.tryParse(_flowCtrl.text.trim()) == null),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _pipeLenCtrl,
                keyboardType: TextInputType.number,
                decoration: _inputDeco('طول خط الضخ (متر) *', err: _hasError && double.tryParse(_pipeLenCtrl.text.trim()) == null),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'حجم خط الضخ',
                hintText: '-- اختر حجم خط الضخ --',
                value: _pipeSize,
                hasError: _hasError && _pipeSize == null,
                options: const [
                  SamPickerOption(value: '0.25', label: 'ربع هنش — 1/4"'),
                  SamPickerOption(value: '0.5', label: 'نصف هنش — 1/2"'),
                  SamPickerOption(value: '1', label: '1 هنش'),
                  SamPickerOption(value: '2', label: '2 هنش'),
                  SamPickerOption(value: '3', label: '3 هنش'),
                  SamPickerOption(value: '4', label: '4 هنش'),
                  SamPickerOption(value: '6', label: '6 هنش'),
                ],
                onChanged: (v) => setState(() => _pipeSize = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'قدرة اللوح الشمسي',
                hintText: '-- اختر قدرة اللوح --',
                value: _panelW,
                hasError: _hasError && _panelW == null,
                options: const [
                  SamPickerOption(value: '550', label: '550 واط'),
                  SamPickerOption(value: '585', label: '585 واط'),
                  SamPickerOption(value: '650', label: '650 واط'),
                ],
                onChanged: (v) => setState(() => _panelW = v),
              ),
              const SizedBox(height: 10),
              const Row(
                children: [
                  Flexible(child: Text('طول / مسافة كابل الغطاس (متر) ونوع الكابل', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46)))),
                  Text(' *', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 11,
                    child: TextField(
                      controller: _cableDistCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDeco('المسافة (متر)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 10,
                    child: InstantCloseDropdownField(
                      label: '',
                      hintText: '-- نوع الكابل --',
                      value: _metal,
                      isRequired: false,
                      hasError: _hasError && _metal == null,
                      options: const [
                        SamPickerOption(value: 'copper', label: 'نحاس (Copper)'),
                        SamPickerOption(value: 'aluminum', label: 'ألمنيوم (Aluminum)'),
                      ],
                      onChanged: (v) => setState(() => _metal = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _calcPump,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D3B46),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
                ),
                child: const Text('💧 احسب الغطاس والمنظومة وخط الضخ', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              if (_res != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFF1FAF5), Color(0xFFEDF7FA)]),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF96CFB8), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _kpiChip('حجم الغطاس', '${(_res!['pumpKw'] as double).toStringAsFixed(1)} كيلوواط', '${_res!['hpVal']} HP • ${_res!['pumpFrameLabel']}'),
                          _kpiChip('المراوح المطلوبة للغطاس', '${_res!['impellers']} مراوح', _res!['impellerDesc'] as String),
                          _kpiChip('الاحتكاك (طول ${_res!['pipeLen']} م)', '${(_res!['friction'] as double).toStringAsFixed(1)} م', 'خط ${_res!['pipe']} هنش'),
                          _kpiChip('كابل الغطاس (${_res!['metalAr']})', '${_res!['cabMm2']} mm²', 'مسافة ${_res!['cabDist']} م'),
                          _kpiChip('الارتفاع الكلي TDH والألواح', '${(_res!['tdh'] as double).toStringAsFixed(1)} م', '${_res!['panels']} لوح (${_res!['panelW']}W)'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () => showQuoteOrGuestPrompt(
                          context,
                          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SamStoreScreen(openInvoiceDirectly: true))),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF5B014),
                          foregroundColor: const Color(0xFF111111),
                        ),
                        child: const Text('🧾 فاتورة عرض السعر', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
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
  bool _inQuoteView = false;
  bool _showInv = false;
  bool _sent = false;
  bool _phoneErr = false;

  @override
  void initState() {
    super.initState();
    _inQuoteView = widget.openInvoiceDirectly;
    _showInv = widget.openInvoiceDirectly;
    if (SamAppState.instance.invoiceItems.isEmpty) {
      SamAppState.instance.buildInvoiceForCurrentStudy();
    }
  }

  void _openShop(String shopName) {
    setState(() {
      _store = shopName;
      SamAppState.instance.lastStoreName = shopName;
      SamAppState.instance.buildInvoiceForCurrentStudy();
      _inQuoteView = true;
      _showInv = false;
      _sent = false;
      _phoneErr = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final st = SamAppState.instance;
    double sub = 0;
    for (final it in st.invoiceItems) {
      sub += it.total;
    }
    final fee = st.lastWithInstall ? ((sub * (st.installRatePct / 100.0)) * 100).round() / 100.0 : 0.0;
    final grand = sub + fee;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('🏪 متاجر المنظومات الشمسية', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      ),
      bottomNavigationBar: BottomScreenActionsBar(onBack: () => Navigator.of(context).pop()),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (!_inQuoteView)
            _sectionCard(
              title: '🏪 متاجر المنظومات الشمسية المعتمدة',
              children: [
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: SamAppState.stores.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (ctx, idx) {
                    final s = SamAppState.stores[idx];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _openShop(s.name),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFFFFFFF), Color(0xFFF3F9F6)]),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFB9D9CD), width: 1.8),
                          boxShadow: const [BoxShadow(color: Color(0x0F0D3B46), blurRadius: 14, offset: Offset(0, 4))],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFD5E6E0), width: 1.5),
                              ),
                              child: Center(child: Text(s.icon, style: const TextStyle(fontSize: 26))),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              s.subTitle,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Color(0xFF2E8B57)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.desc,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10, color: Color(0xFF586F76)),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(color: const Color(0xFF2E8B57), borderRadius: BorderRadius.circular(8)),
                              child: const Text('🛒 اختيار المتجر', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            )
          else
            _sectionCard(
              title: '🏪 $_store',
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _inQuoteView = false),
                    child: const Text('🏪 قائمة المتاجر', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                  ),
                ),
                const SizedBox(height: 8),
                InstantCloseDropdownField(
                  label: 'المتجر المختار',
                  hintText: '-- اختر المتجر --',
                  value: _store,
                  options: SamAppState.stores.map((k) => SamPickerOption(value: k.name, label: '${k.icon} ${k.name}')).toList(),
                  onChanged: (v) => setState(() {
                    _store = v ?? _store;
                    st.lastStoreName = _store;
                    st.buildInvoiceForCurrentStudy();
                  }),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _inputDeco('رقم هاتف التواصل * (مثال: 77xxxxxxx)', err: _phoneErr),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    final ph = _phoneCtrl.text.trim();
                    if (ph.isEmpty) {
                      setState(() => _phoneErr = true);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعبئة الحقل مطلوب')));
                      return;
                    }
                    setState(() {
                      _phoneErr = false;
                      st.lastClientPhone = ph;
                      st.buildInvoiceForCurrentStudy();
                      _showInv = true;
                      _sent = false;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5B014),
                    foregroundColor: const Color(0xFF111111),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('🧾 عرض الفاتورة بالتكلفة الإجمالية', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
                if (_showInv) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF0D3B46), width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('فاتورة عرض سعر / طلب شراء — $_store', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                        const SizedBox(height: 4),
                        Text(
                          'المتجر: $_store | رقم التواصل: ${st.lastClientPhone} | ${st.lastWithInstall ? 'مع التركيب' : 'بدون تركيب'} | ${st.lastWithGrounding ? 'مع منظومة التاريض ( الصواعق )' : 'بدون منظومة التاريض ( الصواعق )'}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF586F76), fontWeight: FontWeight.w600),
                        ),
                        const Divider(height: 16),
                        ...List.generate(st.invoiceItems.length, (i) {
                          final it = st.invoiceItems[i];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Text('${i + 1}', style: const TextStyle(fontWeight: FontWeight.w800)),
                            title: Text(it.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                            subtitle: Text('الكمية: ${it.qty} × \$${it.unitPrice.toStringAsFixed(2)}'),
                            trailing: Text('\$${it.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          );
                        }),
                        if (st.lastWithInstall)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text('🛠️ التركيب والتشغيل (${st.installRatePct.toInt()}%)', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2E8B57))),
                            trailing: Text('\$${fee.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1FAF5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF2E8B57), width: 1.5),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('الإجمالي الكلي التقديري:', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                              Text('\$${grand.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🖨️ جاهز للطباعة / PDF'))),
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white),
                                child: const Text('🖨️ طباعة الفاتورة PDF', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => setState(() => _sent = true),
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2E8B57), foregroundColor: Colors.white),
                                child: const Text('📤 إرسال الطلب للمتجر', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
                              ),
                            ),
                          ],
                        ),
                        if (_sent) ...[
                          const SizedBox(height: 8),
                          Text('✓ تم إرسال الطلب إلى $_store بنجاح.', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF2E8B57))),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class StudiesHistoryScreen extends StatelessWidget {
  const StudiesHistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final list = SamAppState.instance.studies;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('📂 سجل الدراسات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      ),
      bottomNavigationBar: BottomScreenActionsBar(onBack: () => Navigator.of(context).pop()),
      body: list.isEmpty
          ? const Center(child: Text('لا توجد دراسات محفوظة بعد.', style: TextStyle(color: Color(0xFF586F76), fontWeight: FontWeight.w700)))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              itemBuilder: (ctx, i) {
                final s = list[i];
                return _sectionCard(
                  title: '${s.title} (${s.type})',
                  children: [
                    Text(s.dateStr, style: const TextStyle(fontSize: 12, color: Color(0xFF2E8B57), fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text(s.details, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                );
              },
            ),
    );
  }
}

class SamInstructionsScreen extends StatefulWidget {
  const SamInstructionsScreen({super.key});
  @override
  State<SamInstructionsScreen> createState() => _SamInstructionsScreenState();
}

class _SamInstructionsScreenState extends State<SamInstructionsScreen> {
  String _cat = 'guide';
  Map<String, String>? _selectedTopic;

  static const List> _topics = [
    {
      'cat': 'guide',
      'icon': '☀️',
      'title': 'مكونات النظام الشمسي',
      'sub': 'الألواح، منظم الشحن MPPT/PWM، البطاريات، الإنفرتر، والحماية.',
      'body': 'يتكون النظام الشمسي من الألواح الشمسية والبطاريات والإنفرتر ومنظم الشحن وقواطع الحماية والتأريض.',
    },
    {
      'cat': 'guide',
      'icon': '🔋',
      'title': 'أنواع البطاريات وعمق التفريغ',
      'sub': 'الليثيوم، الجل، AGM، والرصاص الحمضية.',
      'body': 'بطاريات الليثيوم تسمح بتفريغ أعمق وعمر أطول، بينما يوصى للجل والرصاص بعدم تجاوز 50% من سعتها.',
    },
    {
      'cat': 'connections',
      'icon': '🔗',
      'title': 'توصيل الألواح على التوالي والتوازي',
      'sub': 'رفع الجهد بالتوالي ورفع التيار بالتوازي.',
      'body': 'التوالي يجمع الفولتية ويثبت التيار، والتوازي يجمع التيار ويثبت الفولتية.',
    },
    {
      'cat': 'connections',
      'icon': '🛡️',
      'title': 'منظومة التاريض ( الصواعق ) والحماية',
      'sub': 'قواطع DC/AC ومانعات الصواعق والتأريض.',
      'body': 'تركيب قواطع الحماية ومانعات الصواعق والتأريض يحمي المعدات والأفراد.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = _topics.where((t) => t['cat'] == _cat).toList();
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('📘 تعليمات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      ),
      bottomNavigationBar: BottomScreenActionsBar(onBack: () => Navigator.of(context).pop()),
      body: _selectedTopic != null
          ? ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _sectionCard(
                  title: '${_selectedTopic!['icon']} ${_selectedTopic!['title']}',
                  children: [
                    Text(_selectedTopic!['sub']!, style: const TextStyle(color: Color(0xFF2E8B57), fontWeight: FontWeight.w800)),
                    const SizedBox(height: 10),
                    Text(_selectedTopic!['body']!, style: const TextStyle(fontSize: 14, height: 1.6)),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => setState(() => _selectedTopic = null),
                      child: const Text('↩ قائمة التعليمات', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ],
                ),
              ],
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() => _cat = 'guide'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _cat == 'guide' ? const Color(0xFF0D3B46) : Colors.white,
                          foregroundColor: _cat == 'guide' ? Colors.white : const Color(0xFF0D3B46),
                        ),
                        child: const Text('📖 الدليل', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => setState(() => _cat = 'connections'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _cat == 'connections' ? const Color(0xFF0D3B46) : Colors.white,
                          foregroundColor: _cat == 'connections' ? Colors.white : const Color(0xFF0D3B46),
                        ),
                        child: const Text('🔌 التوصيلات', style: TextStyle(fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...filtered.map((t) => InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _selectedTopic = t),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F172A),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF1E3A5F), width: 1.5),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: const BoxDecoration(color: Color(0xFF1D4ED8), shape: BoxShape.circle),
                              child: Center(child: Text(t['icon']!, style: const TextStyle(fontSize: 20))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t['title']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                                  const SizedBox(height: 3),
                                  Text(t['sub']!, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12)),
                                ],
                              ),
                            ),
                            const Text('←', style: TextStyle(color: Colors.white, fontSize: 16)),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
    );
  }
}

Widget _kpiChip(String lbl, String val, String sub) {
  return Container(
    width: 155,
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border(
        top: const BorderSide(color: Color(0xFF2E8B57), width: 4),
        left: BorderSide(color: Colors.teal.shade100),
        right: BorderSide(color: Colors.teal.shade100),
        bottom: BorderSide(color: Colors.teal.shade100),
      ),
    ),
    child: Column(
      children: [
        Text(lbl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, color: Color(0xFF586F76), fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(val, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
        const SizedBox(height: 2),
        Text(sub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Color(0xFF586F76), fontWeight: FontWeight.w700)),
      ],
    ),
  );
}

Widget _sectionCard({required String title, required List<Widget> children}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFD2DFE3)),
      boxShadow: const [BoxShadow(color: Color(0x140D3B46), blurRadius: 24, offset: Offset(0, 8))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(right: 10),
          decoration: const BoxDecoration(border: Border(right: BorderSide(color: Color(0xFFF5B014), width: 4))),
          child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0D3B46))),
        ),
        const SizedBox(height: 14),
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
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: err ? Colors.red : const Color(0xFFD2DFE3), width: 1.5),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: err ? Colors.red : const Color(0xFFD2DFE3), width: 1.5),
    ),
  );
}
