import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_preferences_controller.dart';
import 'store_invoice_screen.dart';

class PumpSolarCalcScreen extends StatefulWidget {
  final Future<void> Function(String summary, double estUsd) onCalculated;
  const PumpSolarCalcScreen({super.key, required this.onCalculated});

  @override
  State<PumpSolarCalcScreen> createState() => _PumpSolarCalcScreenState();
}

class _PumpSolarCalcScreenState extends State<PumpSolarCalcScreen> {
  final _depthCtrl = TextEditingController();
  final _tankCtrl = TextEditingController();
  final _flowCtrl = TextEditingController();
  final _pipeLenCtrl = TextEditingController();
  final _cableDistCtrl = TextEditingController();
  String? _pipeInch;
  double? _panelWatts;
  bool? _copper;
  String? _resultSummary;
  double _lastUsd = 0;

  Future<void> _calculate() async {
    final depth = double.tryParse(_depthCtrl.text.trim()) ?? 0.0;
    final tank = double.tryParse(_tankCtrl.text.trim()) ?? 0.0;
    final flowMinL = double.tryParse(_flowCtrl.text.trim()) ?? 0.0;
    final pipeLen = double.tryParse(_pipeLenCtrl.text.trim()) ?? 0.0;
    final cabDist = double.tryParse(_cableDistCtrl.text.trim()) ?? 0.0;
    if (_pipeInch == null || _panelWatts == null || _copper == null || depth <= 0 || flowMinL <= 0 || cabDist <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تعبئة جميع الحقول المطلوبة للغطاس والمنظومة')),
      );
      return;
    }
    final pipeInchVal = _pipeInch!;
    final panelWVal = _panelWatts!;
    final copperVal = _copper!;

    const diamMap = {
      '0.25': 0.010,
      '0.5': 0.015,
      '1': 0.025,
      '2': 0.050,
      '3': 0.080,
      '4': 0.100,
      '6': 0.150,
    };
    final diamM = diamMap[pipeInchVal] ?? 0.050;
    final flowHr = (flowMinL * 60.0) / 1000.0;
    final qM3s = flowHr / 3600.0;
    final areaM2 = pi * pow(diamM / 2.0, 2);
    final vel = areaM2 > 0 ? (qM3s / areaM2) : 1.5;

    final totalRun = depth + tank + pipeLen;
    var friction = 0.016 * (totalRun / max(diamM, 0.008)) * (pow(vel, 2) / (2.0 * 9.81));
    friction = max(friction, (pipeLen * 0.024) + ((depth + tank) * 0.012));

    final tdh = depth + tank + friction;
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
    final isLarge = flowHr >= 10 || pumpKw >= 5.5 || (double.tryParse(pipeInchVal) ?? 2) >= 2;
    final headPerImpeller = isLarge ? 19.5 : 10.5;
    final impellers = max(1, (tdh / headPerImpeller).round());
    final panels = max(1, (((pumpKw * 1.35) * 1000.0) / max(panelWVal, 50)).ceil());
    final pV = pumpKw >= 3.0 ? 380.0 : 220.0;
    final cabMm2 = calcStandardCableMm2(
      amps: (pumpKw * 1000.0) / (pumpKw >= 3.0 ? (1.732 * pV) : pV),
      distanceMeters: cabDist,
      voltage: pV,
      isCopper: copperVal,
      allowedDropPct: 3.0,
      isThreePhase: pumpKw >= 3.0,
    );

    final isLargeFrame = (flowHr >= 10 || pumpKw >= 5.5 || (double.tryParse(pipeInchVal) ?? 2) >= 2);
    final pumpFrameLabel = isLargeFrame ? 'غطاس 6 إنش (أكبر من المراوح)' : 'غطاس 4 إنش (أكبر من المراوح)';
    final impellerDesc = isLargeFrame
        ? '$impellers مراوح (مقاس 6" داخلي — أصغر من الغطاس)'
        : '$impellers مراوح (مقاس 4" داخلي — أصغر من الغطاس)';
    final metalAr = copperVal ? 'نحاس' : 'ألمنيوم';
    final estUsd = (panels * panelWVal * 0.15) + (pumpKw * 240) + (impellers * 65);
    final summary =
        'الغطاس: ${pumpKw.toStringAsFixed(1)} كيلوواط ($hpVal HP) — $pumpFrameLabel | المراوح: $impellerDesc | الاحتكاك (طول ${pipeLen.toStringAsFixed(0)} م): ${friction.toStringAsFixed(1)} م | TDH: ${tdh.toStringAsFixed(1)} م | كابل الغطاس ($metalAr • ${cabDist.toStringAsFixed(0)} م): $cabMm2 mm² | الألواح: $panels لوح';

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

  List<List<String>> _pumpResultRows() {
    final depth = double.tryParse(_depthCtrl.text.trim()) ?? 0.0;
    final tank = double.tryParse(_tankCtrl.text.trim()) ?? 0.0;
    final flowMinL = double.tryParse(_flowCtrl.text.trim()) ?? 0.0;
    final pipeLen = double.tryParse(_pipeLenCtrl.text.trim()) ?? 0.0;
    final cabDist = double.tryParse(_cableDistCtrl.text.trim()) ?? 0.0;
    final pipeInchVal = _pipeInch ?? '2';
    final panelWVal = _panelWatts ?? 650.0;
    final copperVal = _copper ?? true;
    const diamMap = {
      '0.25': 0.010,
      '0.5': 0.015,
      '1': 0.025,
      '2': 0.050,
      '3': 0.080,
      '4': 0.100,
      '6': 0.150,
    };
    final diamM = diamMap[pipeInchVal] ?? 0.050;
    final flowHr = (flowMinL * 60.0) / 1000.0;
    final qM3s = flowHr / 3600.0;
    final areaM2 = pi * pow(diamM / 2.0, 2);
    final vel = areaM2 > 0 ? (qM3s / areaM2) : 1.5;
    final totalRun = depth + tank + pipeLen;
    var friction = 0.016 * (totalRun / max(diamM, 0.008)) * (pow(vel, 2) / (2.0 * 9.81));
    friction = max(friction, (pipeLen * 0.024) + ((depth + tank) * 0.012));
    final tdh = depth + tank + friction;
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
    final isLarge = flowHr >= 10 || pumpKw >= 5.5 || (double.tryParse(pipeInchVal) ?? 2) >= 2;
    final headPerImpeller = isLarge ? 19.5 : 10.5;
    final impellers = max(1, (tdh / headPerImpeller).round());
    final panels = max(1, (((pumpKw * 1.35) * 1000.0) / max(panelWVal, 50)).ceil());
    final pV = pumpKw >= 3.0 ? 380.0 : 220.0;
    final cabMm2 = calcStandardCableMm2(
      amps: max((pumpKw * 1000.0) / (pumpKw >= 3.0 ? (1.732 * pV) : pV), 0.1),
      distanceMeters: max(cabDist, 0.1),
      voltage: pV,
      isCopper: copperVal,
      allowedDropPct: 3.0,
      isThreePhase: pumpKw >= 3.0,
    );
    final pumpFrameLabel = isLarge ? 'غطاس 6 إنش (أكبر من المراوح)' : 'غطاس 4 إنش (أكبر من المراوح)';
    final impellerDesc = isLarge
        ? '$impellers مراوح (مقاس 6" داخلي — أصغر من الغطاس)'
        : '$impellers مراوح (مقاس 4" داخلي — أصغر من الغطاس)';
    return [
      ['الغطاس', '${pumpKw.toStringAsFixed(1)} كيلوواط ($hpVal HP) — $pumpFrameLabel'],
      ['المراوح', impellerDesc],
      ['الاحتكاك (طول ${pipeLen.toStringAsFixed(0)} م)', '${friction.toStringAsFixed(1)} م'],
      ['الارتفاع الكلي (TDH)', '${tdh.toStringAsFixed(1)} م'],
      ['كابل الغطاس', '$cabMm2 mm² (${copperVal ? 'نحاس' : 'ألمنيوم'} • ${cabDist.toStringAsFixed(0)} م)'],
      ['الألواح الشمسية', '$panels لوح (${panelWVal.toInt()}W)'],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الغطاسات ورفع المياه')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  TextField(controller: _depthCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العمق الديناميكي للماء (متر)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(controller: _tankCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الارتفاع فوق سطح الأرض (متر)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(controller: _flowCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'كمية الماء (لتر / دقيقة)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(controller: _pipeLenCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'طول خط الضخ (متر)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(value: _pipeInch,
                    hint: const Text('اختر حجم خط الضخ'),
                    decoration: const InputDecoration(labelText: 'حجم خط الضخ', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: '0.25', child: Text('ربع هنش — 1/4"')),
                      DropdownMenuItem(value: '0.5', child: Text('نصف هنش — 1/2"')),
                      DropdownMenuItem(value: '1', child: Text('1 هنش')),
                      DropdownMenuItem(value: '2', child: Text('2 هنش')),
                      DropdownMenuItem(value: '3', child: Text('3 هنش')),
                      DropdownMenuItem(value: '4', child: Text('4 هنش')),
                      DropdownMenuItem(value: '6', child: Text('6 هنش')),
                    ],
                    onChanged: (v) => setState(() => _pipeInch = v),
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
                  Row(
                    children: [
                      Expanded(
                        child: TextField(controller: _cableDistCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'مسافة كابل الغطاس (متر)'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 120,
                        child: DropdownButtonFormField<bool>(
                          value: _copper,
                          hint: const Text('النوع'),
                          isExpanded: true,
                          alignment: AlignmentDirectional.centerStart,
                          decoration: const InputDecoration(labelText: 'نوع الكابل', border: OutlineInputBorder()),
                          items: const [
                            DropdownMenuItem(value: true, child: Text('نحاس')),
                            DropdownMenuItem(value: false, child: Text('ألمنيوم')),
                          ],
                          onChanged: (v) => setState(() => _copper = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate),
                      label: const Text('احسب الغطاس والمنظومة وخط الضخ'),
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
                      'نتائج دراسة الغطاس ورفع المياه',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0D3B46)),
                    ),
                    const SizedBox(height: 8),
                    _buildResultTable(_pumpResultRows()),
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
