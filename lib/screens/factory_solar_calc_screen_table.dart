import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_preferences_controller.dart';
import 'store_invoice_screen.dart';

class FactorySolarCalcScreen extends StatefulWidget {
  final Future<void> Function(String summary, double estUsd) onCalculated;
  const FactorySolarCalcScreen({super.key, required this.onCalculated});

  @override
  State<FactorySolarCalcScreen> createState() => _FactorySolarCalcScreenState();
}

class _FactorySolarCalcScreenState extends State<FactorySolarCalcScreen> {
  bool? _threePhase;
  double? _psh;
  double? _panelWatts;
  bool? _copper;
  final _distCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _hrsCtrl = TextEditingController();
  String? _resultSummary;
  double _lastUsd = 0;

  Future<void> _calculate() async {
    final hp = double.tryParse(_hpCtrl.text.trim()) ?? 0.0;
    final hrs = double.tryParse(_hrsCtrl.text.trim()) ?? 0.0;
    final dist = double.tryParse(_distCtrl.text.trim()) ?? 0.0;
    if (_threePhase == null || _psh == null || _panelWatts == null || _copper == null || hp <= 0 || hrs <= 0 || dist <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تعبئة جميع الحقول المطلوبة للمنظومة الصناعية')),
      );
      return;
    }
    final threePhaseVal = _threePhase!;
    final pshVal = _psh!;
    final panelWVal = _panelWatts!;
    final copperVal = _copper!;

    final totalKw = hp * 0.746;
    final totalKwh = totalKw * hrs;
    final invKva = max(1, (totalKw * 1.4).ceil());
    final panels = max(1, ((((totalKwh / max(pshVal, 0.5)) * 1.22) * 1000.0) / max(panelWVal, 50)).ceil());
    final areaM2 = (panels * 2.8).round();
    final sysV = threePhaseVal ? 380.0 : 220.0;
    final amps = (invKva * 1000.0) / (threePhaseVal ? (1.732 * sysV) : sysV);
    final cabMm2 = calcStandardCableMm2(
      amps: amps,
      distanceMeters: dist,
      voltage: sysV,
      isCopper: copperVal,
      allowedDropPct: 3.0,
      isThreePhase: threePhaseVal,
    );
    final estUsd = (panels * panelWVal * 0.15) + (invKva * 95);
    final summary =
        'الإنفرتر الصناعي: $invKva kVA (${sysV.toInt()}V) | الألواح: $panels لوح (مساحة ~$areaM2 م²) | كابل التغذية: $cabMm2 mm²';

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

  List<List<String>> _factoryResultRows() {
    final hp = double.tryParse(_hpCtrl.text.trim()) ?? 0.0;
    final hrs = double.tryParse(_hrsCtrl.text.trim()) ?? 0.0;
    final dist = double.tryParse(_distCtrl.text.trim()) ?? 0.0;
    final threePhaseVal = _threePhase ?? true;
    final pshVal = _psh ?? 5.5;
    final panelWVal = _panelWatts ?? 650.0;
    final copperVal = _copper ?? true;
    final totalKw = hp * 0.746;
    final totalKwh = totalKw * hrs;
    final invKva = max(1, (totalKw * 1.4).ceil());
    final panels = max(1, ((((totalKwh / max(pshVal, 0.5)) * 1.22) * 1000.0) / max(panelWVal, 50)).ceil());
    final areaM2 = (panels * 2.8).round();
    final sysV = threePhaseVal ? 380.0 : 220.0;
    final amps = (invKva * 1000.0) / (threePhaseVal ? (1.732 * sysV) : sysV);
    final cabMm2 = calcStandardCableMm2(
      amps: max(amps, 0.1),
      distanceMeters: max(dist, 0.1),
      voltage: sysV,
      isCopper: copperVal,
      allowedDropPct: 3.0,
      isThreePhase: threePhaseVal,
    );
    return [
      ['الإنفرتر الصناعي', '$invKva kVA (${sysV.toInt()}V)'],
      ['الألواح الشمسية', '$panels لوح (${panelWVal.toInt()}W)'],
      ['المساحة التقريبية', '~$areaM2 م²'],
      ['كابل التغذية', '$cabMm2 mm² (${copperVal ? 'نحاس' : 'ألمنيوم'})'],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المصانع والورش')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  DropdownButtonFormField<bool>(value: _threePhase,
                    hint: const Text('اختر نظام التغذية'),
                    decoration: const InputDecoration(labelText: 'نظام التغذية الكهربائية', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: true, child: Text('ثلاثي الطور (3-Phase 380V)')),
                      DropdownMenuItem(value: false, child: Text('أحادي الطور (1-Phase 220V)')),
                    ],
                    onChanged: (v) => setState(() => _threePhase = v),
                  isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<double>(value: _psh,
                    hint: const Text('اختر ساعات الذروة'),
                    decoration: const InputDecoration(labelText: 'ساعات الذروة الشمسية (PSH)', border: OutlineInputBorder()),
                    items: const [5.5, 6.0, 6.5]
                        .map((v) => DropdownMenuItem(value: v, child: Text('$v ساعات ذروة')))
                        .toList(),
                    onChanged: (v) => setState(() => _psh = v),
                  isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<double>(value: _panelWatts,
                    hint: const Text('اختر قدرة اللوح'),
                    decoration: const InputDecoration(labelText: 'قدرة اللوح الشمسي', border: OutlineInputBorder()),
                    items: const [550.0, 585.0, 650.0]
                        .map((w) => DropdownMenuItem(value: w, child: Text('${w.toInt()} واط')))
                        .toList(),
                    onChanged: (v) => setState(() => _panelWatts = v),
                  isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<bool>(value: _copper,
                    hint: const Text('اختر نوع الكابل'),
                    decoration: const InputDecoration(labelText: 'نوع كابل التغذية', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: true, child: Text('نحاس (Copper)')),
                      DropdownMenuItem(value: false, child: Text('ألمنيوم (Aluminum)')),
                    ],
                    onChanged: (v) => setState(() => _copper = v),
                  isExpanded: true,
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  TextField(controller: _hpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'إجمالي قدرة المحركات (HP)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(controller: _hrsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'ساعات التشغيل اليومية'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(controller: _distCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'مسافة الكابل (متر)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate),
                      label: const Text('احسب المنظومة الصناعية'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_resultSummary != null)
            Card(
              color: const Color(0xFFEAF7F0),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'نتائج دراسة المصنع / الورشة',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0D3B46)),
                    ),
                    const SizedBox(height: 8),
                    _buildResultTable(_factoryResultRows()),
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
