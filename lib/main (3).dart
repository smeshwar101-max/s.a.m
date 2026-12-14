import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await samPrefs.loadSavedPreferences();
  runApp(const SamEnergyNativeApp());
}

String formatYer(double amount) {
  final rounded = amount.round();
  final str = rounded.toString();
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(str[i]);
  }
  return '${buf.toString()} ر.ي';
}

class AppPreferencesController extends ChangeNotifier {
  static const _kDarkMode = 'sam_dark_mode';
  static const _kInstallRate = 'sam_install_rate_pct';
  static const _kGroundingUsd = 'sam_grounding_usd';
  static const _kExchangeRateYer = 'sam_exchange_rate_yer';
  static const _kStudiesJson = 'sam_saved_studies_v1';

  bool isDarkMode = false;
  double installRatePct = 12.0;
  double groundingUsd = 140.0;
  double exchangeRateYer = 530.0;
  final List<SavedStudyRecord> savedStudies = [];

  Future<void> loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool(_kDarkMode) ?? false;
    installRatePct = (prefs.getDouble(_kInstallRate) ?? 12.0).clamp(0.0, 50.0);
    groundingUsd = (prefs.getDouble(_kGroundingUsd) ?? 140.0).clamp(0.0, 2000.0);
    exchangeRateYer = (prefs.getDouble(_kExchangeRateYer) ?? 530.0).clamp(1.0, 100000.0);

    final rawStudies = prefs.getString(_kStudiesJson);
    savedStudies.clear();
    if (rawStudies != null && rawStudies.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawStudies);
        if (decoded is List) {
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              savedStudies.add(SavedStudyRecord.fromJson(item));
            }
          }
        }
      } catch (_) {}
    }
  }

  Future<void> _persistStudies() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(savedStudies.map((e) => e.toJson()).toList());
    await prefs.setString(_kStudiesJson, encoded);
  }

  Future<void> addStudyRecord(SavedStudyRecord record) async {
    savedStudies.insert(0, record);
    notifyListeners();
    await _persistStudies();
  }

  Future<void> deleteStudyAt(int index) async {
    if (index < 0 || index >= savedStudies.length) return;
    savedStudies.removeAt(index);
    notifyListeners();
    await _persistStudies();
  }

  Future<void> clearAllStudies() async {
    savedStudies.clear();
    notifyListeners();
    await _persistStudies();
  }

  Future<void> toggleDarkMode(bool value) async {
    isDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, isDarkMode);
  }

  Future<void> saveAll({
    required bool darkMode,
    required double installRate,
    required double grounding,
    required double exchangeRate,
  }) async {
    isDarkMode = darkMode;
    installRatePct = installRate.clamp(0.0, 50.0);
    groundingUsd = grounding.clamp(0.0, 2000.0);
    exchangeRateYer = exchangeRate.clamp(1.0, 100000.0);
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, isDarkMode);
    await prefs.setDouble(_kInstallRate, installRatePct);
    await prefs.setDouble(_kGroundingUsd, groundingUsd);
    await prefs.setDouble(_kExchangeRateYer, exchangeRateYer);
  }
}

final AppPreferencesController samPrefs = AppPreferencesController();

class SamEnergyNativeApp extends StatelessWidget {
  const SamEnergyNativeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: samPrefs,
      builder: (context, _) {
        final dark = samPrefs.isDarkMode;
        return Directionality(
          textDirection: TextDirection.rtl,
          child: MaterialApp(
            title: 'سام إنرجي | Sam Energy',
            debugShowCheckedModeBanner: false,
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2E8B57),
                primary: const Color(0xFF0D3B46),
                secondary: const Color(0xFFF5B014),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFEEF3F5),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2E8B57),
                primary: const Color(0xFF1A6B52),
                secondary: const Color(0xFFF5B014),
                brightness: Brightness.dark,
              ),
              scaffoldBackgroundColor: const Color(0xFF0B161B),
              useMaterial3: true,
            ),
            home: const SamHomeMenuScreen(),
          ),
        );
      },
    );
  }
}

class SavedStudyRecord {
  final String title;
  final String category;
  final String summary;
  final String createdAt;
  final double estUsd;

  const SavedStudyRecord({
    required this.title,
    required this.category,
    required this.summary,
    required this.createdAt,
    this.estUsd = 0,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'category': category,
        'summary': summary,
        'createdAt': createdAt,
        'estUsd': estUsd,
      };

  factory SavedStudyRecord.fromJson(Map<String, dynamic> json) {
    return SavedStudyRecord(
      title: (json['title'] as String?) ?? 'دراسة محفوظة',
      category: (json['category'] as String?) ?? 'عام',
      summary: (json['summary'] as String?) ?? '',
      createdAt: (json['createdAt'] as String?) ?? '',
      estUsd: (json['estUsd'] as num?)?.toDouble() ?? 0,
    );
  }
}

class HomeApplianceItem {
  String name;
  String emoji;
  double watts;
  int count;
  double dayHours;
  double nightHours;

  HomeApplianceItem({
    required this.name,
    required this.emoji,
    required this.watts,
    required this.count,
    required this.dayHours,
    required this.nightHours,
  });
}

double calcStandardCableMm2({
  required double amps,
  required double distanceMeters,
  required double voltage,
  required bool isCopper,
  required double allowedDropPct,
  required bool isThreePhase,
}) {
  const stdSizes = [2.5, 4.0, 6.0, 10.0, 16.0, 25.0, 35.0, 50.0, 70.0, 95.0, 120.0, 150.0, 185.0, 240.0];
  final rho = isCopper ? 0.0175 : 0.0283;
  final factor = isThreePhase ? 1.732 : 2.0;
  final maxDropV = max(voltage * (allowedDropPct / 100.0), 0.1);
  final exactMm2 = (factor * max(distanceMeters, 0.1) * max(amps, 0.1) * rho) / maxDropV;
  for (final size in stdSizes) {
    if (size >= exactMm2) return size;
  }
  return 240.0;
}

class SamHomeMenuScreen extends StatefulWidget {
  const SamHomeMenuScreen({super.key});

  @override
  State<SamHomeMenuScreen> createState() => _SamHomeMenuScreenState();
}

class _SamHomeMenuScreenState extends State<SamHomeMenuScreen> {
  Future<void> _recordStudy(String category, String title, String summary, double estUsd) async {
    final nowLabel = TimeOfDay.now().format(context);
    await samPrefs.addStudyRecord(
      SavedStudyRecord(
        title: title,
        category: category,
        summary: summary,
        createdAt: nowLabel,
        estUsd: estUsd,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم احتساب وحفظ الدراسة محلياً في سجل الدراسات')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: samPrefs,
      builder: (context, _) {
        final studiesCount = samPrefs.savedStudies.length;
        final lastRecord = samPrefs.savedStudies.isNotEmpty ? samPrefs.savedStudies.first : null;
        final lastSummary = lastRecord?.summary ?? '';
        final lastEstUsd = lastRecord?.estUsd ?? 0;

        final tiles = [
          _MenuTileData(
            icon: Icons.home_rounded,
            title: 'المنظومة المنزلية',
            subtitle: 'الألواح، الإنفرتر، البطاريات، والكابلات',
            color: const Color(0xFF0D3B46),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HomeSolarCalcScreen(
                  onCalculated: (s, usd) => _recordStudy('منزلية', 'دراسة منظومة منزلية', s, usd),
                ),
              ),
            ),
          ),
          _MenuTileData(
            icon: Icons.factory_rounded,
            title: 'المصانع والورش',
            subtitle: 'أحمال المحركات (HP)، الإنفرتر، وكابل التغذية',
            color: const Color(0xFF145363),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FactorySolarCalcScreen(
                  onCalculated: (s, usd) => _recordStudy('صناعية', 'دراسة مصنع / ورشة', s, usd),
                ),
              ),
            ),
          ),
          _MenuTileData(
            icon: Icons.water_drop_rounded,
            title: 'الغطاسات ورفع المياه',
            subtitle: 'قدرة الغطاس، المراوح، TDH، والأنابيب',
            color: const Color(0xFF2E8B57),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PumpSolarCalcScreen(
                  onCalculated: (s, usd) => _recordStudy('غطاس', 'دراسة غطاس ورفع مياه', s, usd),
                ),
              ),
            ),
          ),
          _MenuTileData(
            icon: Icons.storefront_rounded,
            title: 'متاجر المنظومات والفاتورة',
            subtitle: 'اختيار المتجر، الماركات، التركيب، والتأريض',
            color: const Color(0xFFB47B00),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StoreInvoiceScreen(
                  defaultSummary: lastSummary,
                  defaultBaseUsd: lastEstUsd > 0 ? lastEstUsd : 1850,
                ),
              ),
            ),
          ),
          _MenuTileData(
            icon: Icons.history_rounded,
            title: 'سجل الدراسات',
            subtitle: 'عدد الدراسات المحفوظة: $studiesCount',
            color: const Color(0xFF1F4E5F),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SavedStudiesScreen()),
            ),
          ),
          _MenuTileData(
            icon: Icons.menu_book_rounded,
            title: 'تعليمات وإرشادات',
            subtitle: 'مكونات المنظومة، عمق التفريغ، والتوصيلات',
            color: const Color(0xFF256D49),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InstructionsScreen()),
            ),
          ),
        ];

        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF0D3B46),
            foregroundColor: Colors.white,
            title: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/images/sam_energy_logo.png',
                    width: 36,
                    height: 36,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('سام إنرجي | Sam Energy', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('حاسبة المنظومات الشمسية والغطاسات', style: TextStyle(fontSize: 11, color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_rounded),
                tooltip: 'الإعدادات',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AppSettingsScreen()),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              if (lastRecord != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                  child: Card(
                    child: ListTile(
                      leading: const Icon(Icons.bolt_rounded, color: Color(0xFFB47B00)),
                      title: const Text('آخر دراسة جاهزة للفاتورة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      subtitle: Text(lastRecord.summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                      trailing: TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StoreInvoiceScreen(
                              defaultSummary: lastRecord.summary,
                              defaultBaseUsd: lastRecord.estUsd > 0 ? lastRecord.estUsd : 1850,
                            ),
                          ),
                        ),
                        child: const Text('فتح الفاتورة'),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(14),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: tiles.length,
                  itemBuilder: (context, index) {
                    final t = tiles[index];
                    return InkWell(
                      onTap: t.onTap,
                      borderRadius: BorderRadius.circular(16),
                      child: Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: t.color.withOpacity(0.12),
                                child: Icon(t.icon, color: t.color, size: 28),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                t.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                t.subtitle,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  late bool _darkDraft;
  late final TextEditingController _installCtrl;
  late final TextEditingController _groundCtrl;
  late final TextEditingController _rateYerCtrl;

  @override
  void initState() {
    super.initState();
    _darkDraft = samPrefs.isDarkMode;
    _installCtrl = TextEditingController(text: samPrefs.installRatePct.toStringAsFixed(0));
    _groundCtrl = TextEditingController(text: samPrefs.groundingUsd.toStringAsFixed(0));
    _rateYerCtrl = TextEditingController(text: samPrefs.exchangeRateYer.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _installCtrl.dispose();
    _groundCtrl.dispose();
    _rateYerCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final rate = double.tryParse(_installCtrl.text) ?? samPrefs.installRatePct;
    final ground = double.tryParse(_groundCtrl.text) ?? samPrefs.groundingUsd;
    final exRate = double.tryParse(_rateYerCtrl.text) ?? samPrefs.exchangeRateYer;
    await samPrefs.saveAll(
      darkMode: _darkDraft,
      installRate: rate,
      grounding: ground,
      exchangeRate: exRate,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم حفظ الإعدادات وسعر الصرف محلياً بنجاح')),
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
                  TextField(
                    controller: _rateYerCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'سعر صرف الدولار مقابل الريال اليمني (ر.ي / \$)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _installCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'نسبة التركيب الافتراضية (%)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _groundCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'تكلفة منظومة التأريض الافتراضية (\$)'),
                  ),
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

class _MenuTileData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuTileData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });
}

class HomeSolarCalcScreen extends StatefulWidget {
  final Future<void> Function(String summary, double estUsd) onCalculated;
  const HomeSolarCalcScreen({super.key, required this.onCalculated});

  @override
  State<HomeSolarCalcScreen> createState() => _HomeSolarCalcScreenState();
}

class _HomeSolarCalcScreenState extends State<HomeSolarCalcScreen> {
  double _psh = 5.5;
  String _batteryType = 'lithium';
  String _voltMode = 'auto';
  double _panelWatts = 585;
  final _pvDistCtrl = TextEditingController(text: '15');
  final _batDistCtrl = TextEditingController(text: '3');
  bool _pvCopper = true;
  bool _batCopper = true;

  final List<HomeApplianceItem> _appliances = [
    HomeApplianceItem(name: 'إنارة LED منزلية', emoji: '💡', watts: 120, count: 1, dayHours: 2, nightHours: 6),
    HomeApplianceItem(name: 'شاشة تلفزيون + ريسيفر', emoji: '📺', watts: 110, count: 1, dayHours: 3, nightHours: 5),
    HomeApplianceItem(name: 'ثلاجة إنفرتر', emoji: '🧊', watts: 150, count: 1, dayHours: 10, nightHours: 10),
  ];

  String? _resultSummary;
  double _lastUsd = 0;

  Future<void> _calculate() async {
    double dayWh = 0;
    double nightWh = 0;
    double peakW = 0;
    for (final item in _appliances) {
      dayWh += item.watts * item.count * item.dayHours;
      nightWh += item.watts * item.count * item.nightHours;
      peakW += item.watts * item.count;
    }
    if (peakW <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى إضافة جهاز واحد على الأقل بقدرة صحيحة')),
      );
      return;
    }

    final totalWh = dayWh + nightWh;
    final panelsCount = max(1, (((totalWh / max(_psh, 0.5)) * 1.25) / max(_panelWatts, 50)).ceil());
    final invKva = max(1.0, ((peakW * 1.3) / 1000.0 * 2.0).ceil() / 2.0);
    final sysVolt = _voltMode == 'auto'
        ? (invKva >= 5 ? 48.0 : (invKva >= 2 ? 24.0 : 12.0))
        : (double.tryParse(_voltMode) ?? 48.0);

    final dod = _batteryType == 'lithium' ? 0.85 : 0.50;
    final reqBatKwh = nightWh / (1000.0 * dod * 0.92);
    final pvDist = double.tryParse(_pvDistCtrl.text) ?? 15.0;
    final batDist = double.tryParse(_batDistCtrl.text) ?? 3.0;
    final pvVolt = sysVolt >= 48 ? 120.0 : 60.0;

    final pvCab = calcStandardCableMm2(
      amps: (panelsCount * _panelWatts) / pvVolt,
      distanceMeters: pvDist,
      voltage: pvVolt,
      isCopper: _pvCopper,
      allowedDropPct: 2.0,
      isThreePhase: false,
    );
    final batCab = calcStandardCableMm2(
      amps: (invKva * 1000.0) / sysVolt,
      distanceMeters: batDist,
      voltage: sysVolt,
      isCopper: _batCopper,
      allowedDropPct: 1.5,
      isThreePhase: false,
    );

    final estUsd = (panelsCount * _panelWatts * 0.15) + (invKva * 95) + (reqBatKwh * 165);
    final summary =
        'الألواح: $panelsCount لوح (${_panelWatts.toInt()}W) | الإنفرتر: $invKva kVA (${sysVolt.toInt()}V) | البطاريات: ${reqBatKwh.toStringAsFixed(2)} kWh | كابل PV: $pvCab mm² | كابل البطارية: $batCab mm²';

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
    final nameCtrl = TextEditingController(text: 'مكيف إنفرتر');
    final wattsCtrl = TextEditingController(text: '1200');
    final countCtrl = TextEditingController(text: '1');
    showDialog(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة جهاز منزلي'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الجهاز')),
              TextField(controller: wattsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'القدرة (واط)')),
              TextField(controller: countCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العدد')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () {
                setState(() {
                  _appliances.add(
                    HomeApplianceItem(
                      name: nameCtrl.text.trim().isEmpty ? 'جهاز إضافي' : nameCtrl.text.trim(),
                      emoji: '🔌',
                      watts: double.tryParse(wattsCtrl.text) ?? 100,
                      count: int.tryParse(countCtrl.text) ?? 1,
                      dayHours: 3,
                      nightHours: 4,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المنظومة المنزلية')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('إعدادات النظام والكابلات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<double>(
                    value: _psh,
                    decoration: const InputDecoration(labelText: 'ساعات الذروة الشمسية (PSH)'),
                    items: const [5.0, 5.5, 6.0, 6.5]
                        .map((v) => DropdownMenuItem(value: v, child: Text('$v ساعات ذروة')))
                        .toList(),
                    onChanged: (v) => setState(() => _psh = v ?? 5.5),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _batteryType,
                    decoration: const InputDecoration(labelText: 'نوع البطارية'),
                    items: const [
                      DropdownMenuItem(value: 'lithium', child: Text('ليثيوم (DoD 85%)')),
                      DropdownMenuItem(value: 'gel', child: Text('جيل / أنبوبية (DoD 50%)')),
                    ],
                    onChanged: (v) => setState(() => _batteryType = v ?? 'lithium'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _voltMode,
                    decoration: const InputDecoration(labelText: 'فولتية النظام'),
                    items: const [
                      DropdownMenuItem(value: 'auto', child: Text('تلقائي حسب حجم الإنفرتر')),
                      DropdownMenuItem(value: '12', child: Text('12 فولت')),
                      DropdownMenuItem(value: '24', child: Text('24 فولت')),
                      DropdownMenuItem(value: '48', child: Text('48 فولت')),
                    ],
                    onChanged: (v) => setState(() => _voltMode = v ?? 'auto'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<double>(
                    value: _panelWatts,
                    decoration: const InputDecoration(labelText: 'قدرة اللوح الشمسي'),
                    items: const [550.0, 585.0, 650.0]
                        .map((w) => DropdownMenuItem(value: w, child: Text('${w.toInt()} واط')))
                        .toList(),
                    onChanged: (v) => setState(() => _panelWatts = v ?? 585),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _pvDistCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'مسافة الألواح (متر)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<bool>(
                        value: _pvCopper,
                        items: const [
                          DropdownMenuItem(value: true, child: Text('نحاس')),
                          DropdownMenuItem(value: false, child: Text('ألمنيوم')),
                        ],
                        onChanged: (v) => setState(() => _pvCopper = v ?? true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _batDistCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'مسافة البطاريات (متر)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<bool>(
                        value: _batCopper,
                        items: const [
                          DropdownMenuItem(value: true, child: Text('نحاس')),
                          DropdownMenuItem(value: false, child: Text('ألمنيوم')),
                        ],
                        onChanged: (v) => setState(() => _batCopper = v ?? true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الأجهزة المنزلية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      TextButton.icon(
                        onPressed: _addCustomDeviceDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة جهاز'),
                      ),
                    ],
                  ),
                  ..._appliances.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Text(item.emoji, style: const TextStyle(fontSize: 22)),
                      title: Text('${item.name} (${item.watts.toInt()}W × ${item.count})'),
                      subtitle: Text('نهار: ${item.dayHours}س | ليل: ${item.nightHours}س'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => setState(() => _appliances.removeAt(idx)),
                      ),
                    );
                  }),
                  const SizedBox(height: 10),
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
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _resultSummary!,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0D3B46)),
                    ),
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

class FactorySolarCalcScreen extends StatefulWidget {
  final Future<void> Function(String summary, double estUsd) onCalculated;
  const FactorySolarCalcScreen({super.key, required this.onCalculated});

  @override
  State<FactorySolarCalcScreen> createState() => _FactorySolarCalcScreenState();
}

class _FactorySolarCalcScreenState extends State<FactorySolarCalcScreen> {
  bool _threePhase = true;
  double _psh = 6.0;
  double _panelWatts = 585;
  bool _copper = true;
  final _distCtrl = TextEditingController(text: '25');
  final _hpCtrl = TextEditingController(text: '20');
  final _hrsCtrl = TextEditingController(text: '8');
  String? _resultSummary;
  double _lastUsd = 0;

  Future<void> _calculate() async {
    final dist = double.tryParse(_distCtrl.text) ?? 25.0;
    final hp = double.tryParse(_hpCtrl.text) ?? 20.0;
    final hrs = double.tryParse(_hrsCtrl.text) ?? 8.0;

    final totalKw = hp * 0.746;
    final totalKwh = totalKw * hrs;
    final invKva = max(1, (totalKw * 1.4).ceil());
    final panels = max(1, ((((totalKwh / max(_psh, 0.5)) * 1.22) * 1000.0) / max(_panelWatts, 50)).ceil());
    final areaM2 = (panels * 2.8).round();
    final sysV = _threePhase ? 380.0 : 220.0;
    final amps = (invKva * 1000.0) / (_threePhase ? (1.732 * sysV) : sysV);
    final cabMm2 = calcStandardCableMm2(
      amps: amps,
      distanceMeters: dist,
      voltage: sysV,
      isCopper: _copper,
      allowedDropPct: 3.0,
      isThreePhase: _threePhase,
    );
    final estUsd = (panels * _panelWatts * 0.15) + (invKva * 95);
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
                  DropdownButtonFormField<bool>(
                    value: _threePhase,
                    decoration: const InputDecoration(labelText: 'نظام التغذية الكهربائية'),
                    items: const [
                      DropdownMenuItem(value: true, child: Text('ثلاثي الطور (3-Phase 380V)')),
                      DropdownMenuItem(value: false, child: Text('أحادي الطور (1-Phase 220V)')),
                    ],
                    onChanged: (v) => setState(() => _threePhase = v ?? true),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<double>(
                    value: _psh,
                    decoration: const InputDecoration(labelText: 'ساعات الذروة الشمسية (PSH)'),
                    items: const [5.5, 6.0, 6.5]
                        .map((v) => DropdownMenuItem(value: v, child: Text('$v ساعات ذروة')))
                        .toList(),
                    onChanged: (v) => setState(() => _psh = v ?? 6.0),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<double>(
                    value: _panelWatts,
                    decoration: const InputDecoration(labelText: 'قدرة اللوح الشمسي'),
                    items: const [550.0, 585.0, 650.0]
                        .map((w) => DropdownMenuItem(value: w, child: Text('${w.toInt()} واط')))
                        .toList(),
                    onChanged: (v) => setState(() => _panelWatts = v ?? 585),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<bool>(
                    value: _copper,
                    decoration: const InputDecoration(labelText: 'نوع كابل التغذية'),
                    items: const [
                      DropdownMenuItem(value: true, child: Text('نحاس (Copper)')),
                      DropdownMenuItem(value: false, child: Text('ألمنيوم (Aluminum)')),
                    ],
                    onChanged: (v) => setState(() => _copper = v ?? true),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _hpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'إجمالي قدرة المحركات (HP)'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _hrsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'ساعات التشغيل اليومية'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _distCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'مسافة الكابل (متر)'),
                  ),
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
                    Text(
                      _resultSummary!,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0D3B46)),
                    ),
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

class PumpSolarCalcScreen extends StatefulWidget {
  final Future<void> Function(String summary, double estUsd) onCalculated;
  const PumpSolarCalcScreen({super.key, required this.onCalculated});

  @override
  State<PumpSolarCalcScreen> createState() => _PumpSolarCalcScreenState();
}

class _PumpSolarCalcScreenState extends State<PumpSolarCalcScreen> {
  final _depthCtrl = TextEditingController(text: '120');
  final _tankCtrl = TextEditingController(text: '10');
  final _flowCtrl = TextEditingController(text: '150');
  final _pipeLenCtrl = TextEditingController(text: '80');
  final _cableDistCtrl = TextEditingController(text: '130');
  String _pipeInch = '2';
  double _panelWatts = 650;
  bool _copper = true;
  String? _resultSummary;
  double _lastUsd = 0;

  Future<void> _calculate() async {
    final depth = max(0.1, double.tryParse(_depthCtrl.text) ?? 120.0);
    final tank = max(0.0, double.tryParse(_tankCtrl.text) ?? 10.0);
    final flowMinL = max(1.0, double.tryParse(_flowCtrl.text) ?? 150.0);
    final pipeLen = max(0.0, double.tryParse(_pipeLenCtrl.text) ?? 80.0);
    final cabDist = max(1.0, double.tryParse(_cableDistCtrl.text) ?? depth);

    const diamMap = {
      '0.25': 0.010,
      '0.5': 0.015,
      '1': 0.025,
      '2': 0.050,
      '3': 0.080,
      '4': 0.100,
      '6': 0.150,
    };
    final diamM = diamMap[_pipeInch] ?? 0.050;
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
    final isLarge = flowHr >= 10 || pumpKw >= 5.5 || (double.tryParse(_pipeInch) ?? 2) >= 2;
    final headPerImpeller = isLarge ? 19.5 : 10.5;
    final impellers = max(1, (tdh / headPerImpeller).round());
    final panels = max(1, (((pumpKw * 1.35) * 1000.0) / max(_panelWatts, 50)).ceil());
    final pV = pumpKw >= 3.0 ? 380.0 : 220.0;
    final cabMm2 = calcStandardCableMm2(
      amps: (pumpKw * 1000.0) / (pumpKw >= 3.0 ? (1.732 * pV) : pV),
      distanceMeters: cabDist,
      voltage: pV,
      isCopper: _copper,
      allowedDropPct: 3.0,
      isThreePhase: pumpKw >= 3.0,
    );

    final estUsd = (panels * _panelWatts * 0.15) + (pumpKw * 240) + (impellers * 65);
    final summary =
        'الغطاس: ${pumpKw.toStringAsFixed(1)} kW ($hpVal HP) | المراوح: $impellers مراوح | TDH: ${tdh.toStringAsFixed(1)} م (الاحتكاك ${friction.toStringAsFixed(1)} م) | الكابل: $cabMm2 mm² | الألواح: $panels لوح';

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
                  TextField(controller: _depthCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'العمق الديناميكي للماء (متر)')),
                  const SizedBox(height: 8),
                  TextField(controller: _tankCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الارتفاع فوق سطح الأرض (متر)')),
                  const SizedBox(height: 8),
                  TextField(controller: _flowCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'كمية الماء (لتر / دقيقة)')),
                  const SizedBox(height: 8),
                  TextField(controller: _pipeLenCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'طول خط الضخ (متر)')),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _pipeInch,
                    decoration: const InputDecoration(labelText: 'حجم خط الضخ'),
                    items: const [
                      DropdownMenuItem(value: '0.25', child: Text('ربع هنش — 1/4"')),
                      DropdownMenuItem(value: '0.5', child: Text('نصف هنش — 1/2"')),
                      DropdownMenuItem(value: '1', child: Text('1 هنش')),
                      DropdownMenuItem(value: '2', child: Text('2 هنش')),
                      DropdownMenuItem(value: '3', child: Text('3 هنش')),
                      DropdownMenuItem(value: '4', child: Text('4 هنش')),
                      DropdownMenuItem(value: '6', child: Text('6 هنش')),
                    ],
                    onChanged: (v) => setState(() => _pipeInch = v ?? '2'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<double>(
                    value: _panelWatts,
                    decoration: const InputDecoration(labelText: 'قدرة اللوح الشمسي'),
                    items: const [550.0, 585.0, 650.0]
                        .map((w) => DropdownMenuItem(value: w, child: Text('${w.toInt()} واط')))
                        .toList(),
                    onChanged: (v) => setState(() => _panelWatts = v ?? 650),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cableDistCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'مسافة كابل الغطاس (متر)'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<bool>(
                        value: _copper,
                        items: const [
                          DropdownMenuItem(value: true, child: Text('نحاس')),
                          DropdownMenuItem(value: false, child: Text('ألمنيوم')),
                        ],
                        onChanged: (v) => setState(() => _copper = v ?? true),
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
                    Text(
                      _resultSummary!,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0D3B46)),
                    ),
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
  static const stores = [
    'متجر سام انرجي (Sam Energy)',
    'متجر البكري للطاقة الشمسية',
    'متجر الحجاجي للطاقة الشمسية',
    'متجر المقبلي للطاقة الشمسية',
    'الراعبي للطاقة الشمسية (Al-Raebi For Solar Energy)',
    'ملك الطاقة - حمود جرمان وأخوانة (GEN GARMAN)',
    'مؤسسة الحمزي التجارية',
    'أكتس لأنظمة الطاقة وحلولها (ACTES)',
  ];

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
      'فاتورة تقديرية - $_selectedStore',
      if (phone.isNotEmpty) 'رقم التواصل: $phone',
      if (widget.defaultSummary.isNotEmpty) 'الدراسة: ${widget.defaultSummary}',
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

  @override
  Widget build(BuildContext context) {
    final rateYer = max(1.0, double.tryParse(_rateCtrl.text) ?? samPrefs.exchangeRateYer);
    final groundingUsd = _withGrounding ? samPrefs.groundingUsd : 0.0;
    final subUsd = widget.defaultBaseUsd + groundingUsd;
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
                  DropdownButtonFormField<String>(
                    value: _selectedStore,
                    decoration: const InputDecoration(labelText: 'اختر المتجر المعتمد'),
                    items: stores.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() => _selectedStore = v ?? stores.first),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _rateCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'سعر الصرف (ريال يمني لكل 1 دولار)'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    maxLength: 9,
                    decoration: const InputDecoration(labelText: 'رقم هاتف التواصل (9 أرقام)'),
                  ),
                  DropdownButtonFormField<String>(
                    value: _panelBrand,
                    decoration: const InputDecoration(labelText: 'ماركة الألواح'),
                    items: const ['تارينا', 'جينكو', 'جي اي']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _panelBrand = v ?? 'تارينا'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _batteryBrand,
                    decoration: const InputDecoration(labelText: 'ماركة البطارية'),
                    items: const ['ليثيوم', 'جيل', 'اسيت']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _batteryBrand = v ?? 'ليثيوم'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _inverterBrand,
                    decoration: const InputDecoration(labelText: 'ماركة الإنفرتر'),
                    items: const ['Deye', 'Growatt', 'SOFAR', 'Huawei']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _inverterBrand = v ?? 'Deye'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _cableBrand,
                    decoration: const InputDecoration(labelText: 'ماركة الأسلاك'),
                    items: const ['بحرة سعودي', 'اسباني', 'ماليزي', 'صيني', 'نوكبا سعودر', 'نوكيا صيني']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _cableBrand = v ?? 'بحرة سعودي'),
                  ),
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

class SavedStudiesScreen extends StatefulWidget {
  const SavedStudiesScreen({super.key});

  @override
  State<SavedStudiesScreen> createState() => _SavedStudiesScreenState();
}

class _SavedStudiesScreenState extends State<SavedStudiesScreen> {
  String _selectedCategory = 'الكل';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: samPrefs,
      builder: (context, _) {
        final allRecords = samPrefs.savedStudies;
        final filtered = _selectedCategory == 'الكل'
            ? allRecords
            : allRecords.where((r) => r.category == _selectedCategory).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('سجل الدراسات'),
            actions: [
              if (allRecords.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep),
                  tooltip: 'مسح السجل',
                  onPressed: () async {
                    await samPrefs.clearAllStudies();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم مسح سجل الدراسات المحفوظة')),
                    );
                  },
                ),
            ],
          ),
          body: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                child: Row(
                  children: ['الكل', 'منزلية', 'صناعية', 'غطاس'].map((cat) {
                    final selected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('لا توجد دراسات مطابقة للفلتر'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final r = filtered[index];
                          final realIndex = allRecords.indexOf(r);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              title: Text('${r.title} (${r.category})'),
                              subtitle: Text('${r.summary}\nالوقت: ${r.createdAt}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.copy),
                                    tooltip: 'نسخ',
                                    onPressed: () async {
                                      await Clipboard.setData(ClipboardData(text: r.summary));
                                      if (!context.mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('تم نسخ الدراسة')),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    tooltip: 'حذف',
                                    onPressed: () async {
                                      if (realIndex >= 0) {
                                        await samPrefs.deleteStudyAt(realIndex);
                                      }
                                    },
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
      },
    );
  }
}

class InstructionsScreen extends StatelessWidget {
  const InstructionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      ('مكونات النظام الشمسي', 'يتكون النظام من الألواح الشمسية لتوليد DC، والإنفرتر أو منظم الشحن، وبنك البطاريات، وقواطع الحماية والكابلات المناسبة.'),
      ('البطاريات وعمق التفريغ DoD', 'يُراعى عمق التفريغ المناسب لكل نوع بطارية (ليثيوم حتى 85%، والجيل والرصاص الحمضية نحو 50%) للحفاظ على الكفاءة والعمر الافتراضي.'),
      ('الغطاسات والضاغط الكلي TDH', 'يشمل الضاغط الكلي العمق الديناميكي للبئر والارتفاع فوق الأرض وفواقد الاحتكاك في خط الضخ لاختيار قدرة الغطاس والمراوح والكابل.'),
      ('التأريض وقواطع الحماية', 'يُوصى بتأريض هياكل الألواح والإنفرتر وتركيب قواطع DC وAC ومانعات الصواعق لحماية المنظومة.'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('تعليمات وإرشادات')),
      body: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(items[index].$1, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(items[index].$2),
              ),
            ),
          );
        },
      ),
    );
  }
}
