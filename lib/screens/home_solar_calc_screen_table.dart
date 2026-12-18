import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_preferences_controller.dart';
import '../models/study_models.dart';
import 'store_invoice_screen.dart';

class HomeSolarCalcScreen extends StatefulWidget {
  final Future<void> Function(String summary, double estUsd) onCalculated;
  const HomeSolarCalcScreen({super.key, required this.onCalculated});

  @override
  State<HomeSolarCalcScreen> createState() => _HomeSolarCalcScreenState();
}

class _HomeSolarCalcScreenState extends State<HomeSolarCalcScreen> {
  double? _psh;
  String? _batteryType;
  String? _voltMode;
  double? _panelWatts;
  final _pvDistCtrl = TextEditingController();
  final _batDistCtrl = TextEditingController();
  bool? _pvCopper;
  bool? _batCopper;

  final List<HomeApplianceItem> _appliances = [];

  String? _resultSummary;
  double _lastUsd = 0;

  @override
  void dispose() {
    _pvDistCtrl.dispose();
    _batDistCtrl.dispose();
    super.dispose();
  }

  double get _totalDayWh => _appliances.fold(0.0, (sum, item) => sum + item.dayWh);
  double get _totalNightWh => _appliances.fold(0.0, (sum, item) => sum + item.nightWh);
  double get _totalPeakW => _appliances.fold(0.0, (sum, item) => sum + (item.watts * item.count));

  void _editApplianceDialog(int index) {
    final item = _appliances[index];
    final nameCtrl = TextEditingController(text: item.name);
    final wattsCtrl = TextEditingController(text: item.watts.toStringAsFixed(0));
    final countCtrl = TextEditingController(text: item.count.toString());
    final dayCtrl = TextEditingController(text: item.dayHours.toStringAsFixed(1));
    final nightCtrl = TextEditingController(text: item.nightHours.toStringAsFixed(1));

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('تعديل: ${item.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(labelText: 'اسم الجهاز'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: wattsCtrl,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(labelText: 'قدرة الجهاز (واط / W)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: countCtrl,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(labelText: 'العدد'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: dayCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(labelText: 'ساعات التشغيل في النهار'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(labelText: 'ساعات التشغيل في الليل'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  item.name = nameCtrl.text.trim().isEmpty ? item.name : nameCtrl.text.trim();
                  item.watts = max(1.0, double.tryParse(wattsCtrl.text.trim()) ?? item.watts);
                  item.count = max(1, int.tryParse(countCtrl.text.trim()) ?? item.count);
                  item.dayHours = max(0.0, double.tryParse(dayCtrl.text.trim()) ?? item.dayHours);
                  item.nightHours = max(0.0, double.tryParse(nightCtrl.text.trim()) ?? item.nightHours);
                });
                Navigator.pop(ctx);
              },
              child: const Text('حفظ التعديل'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _calculate() async {
    final pvDist = double.tryParse(_pvDistCtrl.text.trim()) ?? 0.0;
    final batDist = double.tryParse(_batDistCtrl.text.trim()) ?? 0.0;
    final peakW = _totalPeakW;

    if (_psh == null ||
        _batteryType == null ||
        _voltMode == null ||
        _panelWatts == null ||
        _pvCopper == null ||
        _batCopper == null ||
        pvDist <= 0 ||
        batDist <= 0 ||
        _appliances.isEmpty ||
        peakW <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تعبئة جميع الحقول وإضافة جهاز واحد على الأقل')),
      );
      return;
    }

    final pshVal = _psh!;
    final batTypeVal = _batteryType!;
    final voltModeVal = _voltMode!;
    final panelWVal = _panelWatts!;
    final pvCopVal = _pvCopper!;
    final batCopVal = _batCopper!;

    final dayWh = _totalDayWh;
    final nightWh = _totalNightWh;
    final totalWh = dayWh + nightWh;
    final panelsCount = max(1, (((totalWh / max(pshVal, 0.5)) * 1.25) / max(panelWVal, 50)).ceil());
    final invKva = max(1.0, ((peakW * 1.3) / 1000.0 * 2.0).ceil() / 2.0);
    final sysVolt = voltModeVal == 'auto'
        ? (invKva >= 5 ? 48.0 : (invKva >= 2 ? 24.0 : 12.0))
        : (double.tryParse(voltModeVal) ?? 48.0);

    final dod = batTypeVal == 'lithium' ? 0.85 : 0.50;
    final reqBatKwh = nightWh / (1000.0 * dod * 0.92);
    final pvVolt = sysVolt >= 48 ? 120.0 : 60.0;

    final pvCab = calcStandardCableMm2(
      amps: (panelsCount * panelWVal) / pvVolt,
      distanceMeters: pvDist,
      voltage: pvVolt,
      isCopper: pvCopVal,
      allowedDropPct: 2.0,
      isThreePhase: false,
    );
    final batCab = calcStandardCableMm2(
      amps: (invKva * 1000.0) / sysVolt,
      distanceMeters: batDist,
      voltage: sysVolt,
      isCopper: batCopVal,
      allowedDropPct: 1.5,
      isThreePhase: false,
    );

    final estUsd = (panelsCount * panelWVal * 0.15) + (invKva * 95) + (reqBatKwh * 165);
    final summary =
        'الألواح: $panelsCount لوح (${panelWVal.toInt()}W) | الإنفرتر: $invKva kVA (${sysVolt.toInt()}V) | البطاريات: ${reqBatKwh.toStringAsFixed(2)} kWh | استهلاك النهار: ${(dayWh / 1000).toStringAsFixed(2)} kWh، الليل: ${(nightWh / 1000).toStringAsFixed(2)} kWh | كابل PV: $pvCab mm² | كابل البطارية: $batCab mm²';

    setState(() {
      _resultSummary = summary;
      _lastUsd = estUsd;
    });
    await widget.onCalculated(summary, estUsd);
  }

  Future<void> _copySummary() async {
    if (_resultSummary == null) return;
    await Clipboard.setData(ClipboardData(text: _resultSummary!));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم نسخ ملخص الدراسة إلى الحافظة')),
    );
  }

  void _addCustomDeviceDialog() {
    final nameCtrl = TextEditingController();
    final wattsCtrl = TextEditingController();
    final countCtrl = TextEditingController();
    final dayCtrl = TextEditingController();
    final nightCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة جهاز منزلي'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'اسم الجهاز',
                    hintText: 'مثال: مكيف إنفرتر',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: wattsCtrl,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'القدرة (واط / W)',
                    hintText: 'مثال: 1200',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: countCtrl,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'العدد',
                    hintText: 'مثال: 1',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: dayCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'ساعات النهار',
                    hintText: 'مثال: 4',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'ساعات الليل',
                    hintText: 'مثال: 4',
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
            FilledButton(
              onPressed: () {
                final w = double.tryParse(wattsCtrl.text.trim()) ?? 0;
                final c = int.tryParse(countCtrl.text.trim()) ?? 0;
                if (w <= 0 || c <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('يرجى إدخال القدرة والعدد بشكل صحيح')),
                  );
                  return;
                }
                setState(() {
                  _appliances.add(
                    HomeApplianceItem(
                      name: nameCtrl.text.trim().isEmpty ? 'جهاز منزلي' : nameCtrl.text.trim(),
                      emoji: '🔌',
                      watts: w,
                      count: c,
                      dayHours: max(0.0, double.tryParse(dayCtrl.text.trim()) ?? 0),
                      nightHours: max(0.0, double.tryParse(nightCtrl.text.trim()) ?? 0),
                    ),
                  );
                });
                Navigator.pop(ctx);
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultTable(List<List<String>> rows) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF0D3B46).withOpacity(0.18)),
      ),
      child: Table(
        border: TableBorder.symmetric(
          inside: BorderSide(color: const Color(0xFF0D3B46).withOpacity(0.12)),
          borderRadius: BorderRadius.circular(12),
        ),
        columnWidths: const {
          0: IntrinsicColumnWidth(),
          1: FlexColumnWidth(),
        },
        children: rows.map((r) {
          final label = r.isNotEmpty ? r[0] : '';
          final val = r.length > 1 ? r[1] : '';
          return TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Text(
                  label,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    color: Color(0xFF0D3B46),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Text(
                  '\u200F$val',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                    color: Color(0xFF132A31),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  List<List<String>> _homeResultRows() {
    final pshVal = _psh ?? 5.5;
    final batTypeVal = _batteryType ?? 'lithium';
    final voltModeVal = _voltMode ?? 'auto';
    final panelWVal = _panelWatts ?? 550.0;
    final pvCopVal = _pvCopper ?? true;
    final batCopVal = _batCopper ?? true;
    final pvDist = double.tryParse(_pvDistCtrl.text.trim()) ?? 0.0;
    final batDist = double.tryParse(_batDistCtrl.text.trim()) ?? 0.0;
    final dayWh = _totalDayWh;
    final nightWh = _totalNightWh;
    final totalWh = dayWh + nightWh;
    final panelsCount = max(1, (((totalWh / max(pshVal, 0.5)) * 1.25) / max(panelWVal, 50)).ceil());
    final invKva = max(1.0, ((_totalPeakW * 1.3) / 1000.0 * 2.0).ceil() / 2.0);
    final sysVolt = voltModeVal == 'auto'
        ? (invKva >= 5 ? 48.0 : (invKva >= 2 ? 24.0 : 12.0))
        : (double.tryParse(voltModeVal) ?? 48.0);
    final dod = batTypeVal == 'lithium' ? 0.85 : 0.50;
    final reqBatKwh = nightWh / (1000.0 * dod * 0.92);
    final pvVolt = sysVolt >= 48 ? 120.0 : 60.0;
    final pvCab = calcStandardCableMm2(
      amps: (panelsCount * panelWVal) / pvVolt,
      distanceMeters: max(pvDist, 0.1),
      voltage: pvVolt,
      isCopper: pvCopVal,
      allowedDropPct: 2.0,
      isThreePhase: false,
    );
    final batCab = calcStandardCableMm2(
      amps: (invKva * 1000.0) / sysVolt,
      distanceMeters: max(batDist, 0.1),
      voltage: sysVolt,
      isCopper: batCopVal,
      allowedDropPct: 1.5,
      isThreePhase: false,
    );
    return [
      ['الألواح الشمسية', '$panelsCount لوح (${panelWVal.toInt()}W)'],
      ['الإنفرتر', '$invKva kVA (${sysVolt.toInt()}V)'],
      ['سعة البطاريات', '${reqBatKwh.toStringAsFixed(2)} kWh'],
      ['استهلاك النهار', '${(dayWh / 1000).toStringAsFixed(2)} kWh'],
      ['استهلاك الليل', '${(nightWh / 1000).toStringAsFixed(2)} kWh'],
      ['كابل PV', '$pvCab mm² (${pvCopVal ? 'نحاس' : 'ألمنيوم'})'],
      ['كابل البطارية', '$batCab mm² (${batCopVal ? 'نحاس' : 'ألمنيوم'})'],
    ];
  }

  Widget _metricPill(String label, String value, Color accent) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: accent.withOpacity(0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: accent.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: accent),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepBtn(String label, VoidCallback onTap) {
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          minimumSize: const Size(0, 36),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          label,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المنظومة المنزلية')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('إعدادات النظام والكابلات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<double>(
                    value: _psh,
                    hint: const Text('اختر ساعات الذروة الشمسية (PSH)'),
                    isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,
                    decoration: const InputDecoration(
                      labelText: 'ساعات الذروة الشمسية (PSH)',
                      border: OutlineInputBorder(),
                    ),
                    items: const [5.0, 5.5, 6.0, 6.5]
                        .map((v) => DropdownMenuItem(value: v, child: Text('$v ساعات ذروة')))
                        .toList(),
                    onChanged: (v) => setState(() => _psh = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _batteryType,
                    hint: const Text('اختر نوع البطارية'),
                    isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,
                    decoration: const InputDecoration(
                      labelText: 'نوع البطارية',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'lithium', child: Text('ليثيوم (DoD 85%)')),
                      DropdownMenuItem(value: 'gel', child: Text('جيل / أنبوبية (DoD 50%)')),
                    ],
                    onChanged: (v) => setState(() => _batteryType = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _voltMode,
                    hint: const Text('اختر فولتية النظام'),
                    isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,
                    decoration: const InputDecoration(
                      labelText: 'فولتية النظام',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'auto', child: Text('تلقائي حسب حجم الإنفرتر')),
                      DropdownMenuItem(value: '12', child: Text('12 فولت')),
                      DropdownMenuItem(value: '24', child: Text('24 فولت')),
                      DropdownMenuItem(value: '48', child: Text('48 فولت')),
                    ],
                    onChanged: (v) => setState(() => _voltMode = v),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<double>(
                    value: _panelWatts,
                    hint: const Text('اختر قدرة اللوح الشمسي'),
                    isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,
                    decoration: const InputDecoration(
                      labelText: 'قدرة اللوح الشمسي',
                      border: OutlineInputBorder(),
                    ),
                    items: const [550.0, 585.0, 650.0]
                        .map((w) => DropdownMenuItem(value: w, child: Text('${w.toInt()} واط')))
                        .toList(),
                    onChanged: (v) => setState(() => _panelWatts = v),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _pvDistCtrl,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          decoration: const InputDecoration(
                            labelText: 'مسافة الألواح (متر)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<bool>(
                          value: _pvCopper,
                          hint: const Text('النوع'),
                          isExpanded: true,
                          alignment: AlignmentDirectional.centerStart,
                          decoration: const InputDecoration(
                            labelText: 'كابل PV',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: true, child: Text('نحاس')),
                            DropdownMenuItem(value: false, child: Text('ألمنيوم')),
                          ],
                          onChanged: (v) => setState(() => _pvCopper = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _batDistCtrl,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          decoration: const InputDecoration(
                            labelText: 'مسافة البطاريات (متر)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<bool>(
                          value: _batCopper,
                          hint: const Text('النوع'),
                          isExpanded: true,
                          alignment: AlignmentDirectional.centerStart,
                          decoration: const InputDecoration(
                            labelText: 'كابل البطارية',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: true, child: Text('نحاس')),
                            DropdownMenuItem(value: false, child: Text('ألمنيوم')),
                          ],
                          onChanged: (v) => setState(() => _batCopper = v),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الأجهزة المنزلية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      FilledButton.tonalIcon(
                        onPressed: _addCustomDeviceDialog,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('إضافة جهاز'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _metricPill('الذروة', '${_totalPeakW.toInt()} W', const Color(0xFF0D3B46)),
                      const SizedBox(width: 6),
                      _metricPill('استهلاك النهار', '${_totalDayWh.toInt()} Wh', const Color(0xFFB47B00)),
                      const SizedBox(width: 6),
                      _metricPill('استهلاك الليل', '${_totalNightWh.toInt()} Wh', const Color(0xFF2E8B57)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_appliances.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withOpacity(0.35)),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.devices_other_rounded, size: 32, color: Colors.grey),
                          SizedBox(height: 6),
                          Text('لم يتم إضافة أجهزة بعد', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey)),
                          SizedBox(height: 2),
                          Text('اضغط على «إضافة جهاز» لتحديد القدرة وساعات النهار والليل', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    )
                  else
                    ..._appliances.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return Card(
                        elevation: 0,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.grey.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(item.emoji, style: const TextStyle(fontSize: 22)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0D3B46).withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${item.watts.toInt()}W × ${item.count}',
                                      textDirection: TextDirection.ltr,
                                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 19),
                                    tooltip: 'تعديل الوات والساعات',
                                    onPressed: () => _editApplianceDialog(idx),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red, size: 19),
                                    tooltip: 'حذف الجهاز',
                                    onPressed: () => setState(() => _appliances.removeAt(idx)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'النهار: ${item.dayHours.toStringAsFixed(1)} س (${item.dayWh.toInt()} Wh)',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'الليل: ${item.nightHours.toStringAsFixed(1)} س (${item.nightWh.toInt()} Wh)',
                                      textAlign: TextAlign.end,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _stepBtn('+ واط', () {
                                    setState(() {
                                      item.watts = item.watts < 100 ? item.watts + 10 : item.watts + 50;
                                    });
                                  }),
                                  const SizedBox(width: 6),
                                  _stepBtn('- واط', () {
                                    setState(() {
                                      item.watts = max(10.0, item.watts <= 100 ? item.watts - 10 : item.watts - 50);
                                    });
                                  }),
                                  const SizedBox(width: 6),
                                  _stepBtn('+ نهار', () => setState(() => item.dayHours += 0.5)),
                                  const SizedBox(width: 6),
                                  _stepBtn('+ ليل', () => setState(() => item.nightHours += 0.5)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate),
                      label: const Text('احسب المنظومة المنزلية'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_resultSummary != null)
            Card(
              color: const Color(0xFFEAF7F0),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'نتائج دراسة المنظومة المنزلية',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0D3B46)),
                    ),
                    const SizedBox(height: 8),
                    _buildResultTable(_homeResultRows()),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _copySummary,
                          icon: const Icon(Icons.copy, size: 18),
                          label: const Text('نسخ الملخص'),
                        ),
                        FilledButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StoreInvoiceScreen(
                                defaultSummary: _resultSummary!,
                                defaultBaseUsd: _lastUsd > 0 ? _lastUsd : 1850,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.receipt_long, size: 18),
                          label: const Text('إصدار فاتورة'),
                        ),
                      ],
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
