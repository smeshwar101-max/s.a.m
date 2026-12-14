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
  static const _kOwnerInfo = 'sam_owner_info';
  static const _kStudiesJson = 'sam_saved_studies_v1';

  bool isDarkMode = false;
  double installRatePct = 12.0;
  double groundingUsd = 140.0;
  double exchangeRateYer = 530.0;
  String ownerInfo = '';
  final List<SavedStudyRecord> savedStudies = [];

  Future<void> loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode = prefs.getBool(_kDarkMode) ?? false;
    installRatePct = (prefs.getDouble(_kInstallRate) ?? 12.0).clamp(0.0, 50.0);
    groundingUsd = (prefs.getDouble(_kGroundingUsd) ?? 140.0).clamp(0.0, 2000.0);
    exchangeRateYer = (prefs.getDouble(_kExchangeRateYer) ?? 530.0).clamp(1.0, 100000.0);
    ownerInfo = prefs.getString(_kOwnerInfo) ?? '';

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
    required double exchangeRate,
    required String ownerDetails,
  }) async {
    isDarkMode = darkMode;
    exchangeRateYer = exchangeRate.clamp(1.0, 100000.0);
    ownerInfo = ownerDetails.trim();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDarkMode, isDarkMode);
    await prefs.setDouble(_kExchangeRateYer, exchangeRateYer);
    await prefs.setString(_kOwnerInfo, ownerInfo);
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
              actionIconTheme: ActionIconThemeData(
                backButtonIconBuilder: (_) => const Icon(Icons.arrow_forward),
              ),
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
              actionIconTheme: ActionIconThemeData(
                backButtonIconBuilder: (_) => const Icon(Icons.arrow_forward),
              ),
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

  double get dayWh => watts * count * dayHours;
  double get nightWh => watts * count * nightHours;
  double get totalWh => dayWh + nightWh;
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
                  TextField(
                    controller: _rateYerCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'سعر صرف الدولار مقابل الريال اليمني (ر.ي / \$)'),
                    textAlign: TextAlign.right,),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _ownerInfoCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'معلومات صاحب الحساب',
                      hintText: 'الاسم، رقم الهاتف، العنوان أو الفرع...',
                    ),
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

    showDialog
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('تعديل: ${item.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'اسم الجهاز'),
                const SizedBox(height: 8),
                TextField(
                  controller: wattsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'قدرة الجهاز (واط / W)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: countCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'العدد'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: dayCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'ساعات التشغيل في النهار'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'ساعات التشغيل في الليل'),
                ),
              ],
                    textAlign: TextAlign.right,),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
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
                  decoration: const InputDecoration(labelText: 'اسم الجهاز', hintText: 'مثال: مكيف إنفرتر'),
                    textAlign: TextAlign.right,),
                const SizedBox(height: 8),
                TextField(
                  controller: wattsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'القدرة (واط / W)', hintText: 'مثال: 1200'),
                    textAlign: TextAlign.right,),
                const SizedBox(height: 8),
                TextField(
                  controller: countCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'العدد', hintText: 'مثال: 1'),
                    textAlign: TextAlign.right,),
                const SizedBox(height: 8),
                TextField(
                  controller: dayCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'ساعات النهار', hintText: 'مثال: 4'),
                    textAlign: TextAlign.right,),
                const SizedBox(height: 8),
                TextField(
                  controller: nightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'ساعات الليل', hintText: 'مثال: 4'),
                    textAlign: TextAlign.right,),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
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
                    decoration: const InputDecoration(labelText: 'ساعات الذروة الشمسية (PSH)', border: OutlineInputBorder()),
                    items: const [5.0, 5.5, 6.0, 6.5]
                        .map((v) => DropdownMenuItem(value: v, child: Text('$v ساعات ذروة')))
                        .toList(),
                    onChanged: (v) => setState(() => _psh = v),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _batteryType,
                    hint: const Text('اختر نوع البطارية'),
                    decoration: const InputDecoration(labelText: 'نوع البطارية', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'lithium', child: Text('ليثيوم (DoD 85%)')),
                      DropdownMenuItem(value: 'gel', child: Text('جيل / أنبوبية (DoD 50%)')),
                    ],
                    onChanged: (v) => setState(() => _batteryType = v),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: _voltMode,
                    hint: const Text('اختر فولتية النظام'),
                    decoration: const InputDecoration(labelText: 'فولتية النظام', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: 'auto', child: Text('تلقائي حسب حجم الإنفرتر')),
                      DropdownMenuItem(value: '12', child: Text('12 فولت')),
                      DropdownMenuItem(value: '24', child: Text('24 فولت')),
                      DropdownMenuItem(value: '48', child: Text('48 فولت')),
                    ],
                    onChanged: (v) => setState(() => _voltMode = v),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<double>(
                    value: _panelWatts,
                    hint: const Text('اختر قدرة اللوح الشمسي'),
                    decoration: const InputDecoration(labelText: 'قدرة اللوح الشمسي', border: OutlineInputBorder()),
                    items: const [550.0, 585.0, 650.0]
                        .map((w) => DropdownMenuItem(value: w, child: Text('${w.toInt()} واط')))
                        .toList(),
                    onChanged: (v) => setState(() => _panelWatts = v),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: _pvDistCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'مسافة الألواح (متر)', border: OutlineInputBorder()),
                    textAlign: TextAlign.right,),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<bool>(
                          value: _pvCopper,
                          hint: const Text('النوع'),
                          decoration: const InputDecoration(labelText: 'كابل PV', border: OutlineInputBorder()),
                          items: const [
                            DropdownMenuItem(value: true, child: Text('نحاس')),
                            DropdownMenuItem(value: false, child: Text('ألمنيوم')),
                          ],
                          onChanged: (v) => setState(() => _pvCopper = v),
                    alignment: AlignmentDirectional.centerStart,),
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
                          decoration: const InputDecoration(labelText: 'مسافة البطاريات (متر)', border: OutlineInputBorder()),
                    textAlign: TextAlign.right,),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: DropdownButtonFormField<bool>(
                          value: _batCopper,
                          hint: const Text('النوع'),
                          decoration: const InputDecoration(labelText: 'كابل البطارية', border: OutlineInputBorder()),
                          items: const [
                            DropdownMenuItem(value: true, child: Text('نحاس')),
                            DropdownMenuItem(value: false, child: Text('ألمنيوم')),
                          ],
                          onChanged: (v) => setState(() => _batCopper = v),
                    alignment: AlignmentDirectional.centerStart,),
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
                    hint: const Text('اختر نظام التغذية'),
                    decoration: const InputDecoration(labelText: 'نظام التغذية الكهربائية', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: true, child: Text('ثلاثي الطور (3-Phase 380V)')),
                      DropdownMenuItem(value: false, child: Text('أحادي الطور (1-Phase 220V)')),
                    ],
                    onChanged: (v) => setState(() => _threePhase = v),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<double>(
                    value: _psh,
                    hint: const Text('اختر ساعات الذروة'),
                    decoration: const InputDecoration(labelText: 'ساعات الذروة الشمسية (PSH)', border: OutlineInputBorder()),
                    items: const [5.5, 6.0, 6.5]
                        .map((v) => DropdownMenuItem(value: v, child: Text('$v ساعات ذروة')))
                        .toList(),
                    onChanged: (v) => setState(() => _psh = v),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<double>(
                    value: _panelWatts,
                    hint: const Text('اختر قدرة اللوح'),
                    decoration: const InputDecoration(labelText: 'قدرة اللوح الشمسي', border: OutlineInputBorder()),
                    items: const [550.0, 585.0, 650.0]
                        .map((w) => DropdownMenuItem(value: w, child: Text('${w.toInt()} واط')))
                        .toList(),
                    onChanged: (v) => setState(() => _panelWatts = v),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<bool>(
                    value: _copper,
                    hint: const Text('اختر نوع الكابل'),
                    decoration: const InputDecoration(labelText: 'نوع كابل التغذية', border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: true, child: Text('نحاس (Copper)')),
                      DropdownMenuItem(value: false, child: Text('ألمنيوم (Aluminum)')),
                    ],
                    onChanged: (v) => setState(() => _copper = v),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _hpCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'إجمالي قدرة المحركات (HP)'),
                    textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _hrsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'ساعات التشغيل اليومية'),
                    textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _distCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'مسافة الكابل (متر)'),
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
                    textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(controller: _tankCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الارتفاع فوق سطح الأرض (متر)'),
                    textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(controller: _flowCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'كمية الماء (لتر / دقيقة)'),
                    textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(controller: _pipeLenCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'طول خط الضخ (متر)'),
                    textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _pipeInch,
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
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<double>(
                    value: _panelWatts,
                    hint: const Text('اختر قدرة اللوح'),
                    decoration: const InputDecoration(labelText: 'قدرة اللوح الشمسي', border: OutlineInputBorder()),
                    items: const [550.0, 585.0, 650.0]
                        .map((w) => DropdownMenuItem(value: w, child: Text('${w.toInt()} واط')))
                        .toList(),
                    onChanged: (v) => setState(() => _panelWatts = v),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cableDistCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'مسافة كابل الغطاس (متر)'),
                    textAlign: TextAlign.right,),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<bool>(
                        value: _copper,
                        items: const [
                          DropdownMenuItem(value: true, child: Text('نحاس')),
                          DropdownMenuItem(value: false, child: Text('ألمنيوم')),
                        ],
                        onChanged: (v) => setState(() => _copper = v),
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
                  DropdownButtonFormField<String>(
                    value: _selectedStore,
                    decoration: const InputDecoration(labelText: 'اختر المتجر المعتمد'),
                    items: stores.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (v) => setState(() => _selectedStore = v ?? stores.first),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _rateCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'سعر الصرف (ريال يمني لكل 1 دولار)'),
                    textAlign: TextAlign.right,),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    maxLength: 9,
                    decoration: const InputDecoration(labelText: 'رقم هاتف التواصل (9 أرقام)'),
                    textAlign: TextAlign.right,),
                  DropdownButtonFormField<String>(
                    value: _panelBrand,
                    decoration: const InputDecoration(labelText: 'ماركة الألواح'),
                    items: const ['تارينا', 'جينكو', 'جي اي']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _panelBrand = v ?? 'تارينا'),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _batteryBrand,
                    decoration: const InputDecoration(labelText: 'ماركة البطارية'),
                    items: const ['ليثيوم', 'جيل', 'اسيت']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _batteryBrand = v ?? 'ليثيوم'),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _inverterBrand,
                    decoration: const InputDecoration(labelText: 'ماركة الإنفرتر'),
                    items: const ['Deye', 'Growatt', 'SOFAR', 'Huawei']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _inverterBrand = v ?? 'Deye'),
                    alignment: AlignmentDirectional.centerStart,),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _cableBrand,
                    decoration: const InputDecoration(labelText: 'ماركة الأسلاك'),
                    items: const ['بحرة سعودي', 'اسباني', 'ماليزي', 'صيني', 'نوكبا سعودر', 'نوكيا صيني']
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _cableBrand = v ?? 'بحرة سعودي'),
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

class InstructionTopicItem {
  final String cat;
  final String icon;
  final String title;
  final String sub;
  final String body;

  const InstructionTopicItem({
    required this.cat,
    required this.icon,
    required this.title,
    required this.sub,
    required this.body,
  });
}

class InstructionsScreen extends StatefulWidget {
  const InstructionsScreen({super.key});

  @override
  State<InstructionsScreen> createState() => _InstructionsScreenState();
}

class _InstructionsScreenState extends State<InstructionsScreen> {
  String _selectedCat = 'guide';
  InstructionTopicItem? _selectedTopic;

  static const List<InstructionTopicItem> _topics = [
      InstructionTopicItem(cat: 'guide', icon: '☀️', title: 'مكونات النظام الشمسي', sub: 'تعرف على الأجزاء الأساسية لأي نظام شمسي.', body: '1. الألواح الشمسية (Solar Panels): تقوم بتحويل ضوء الشمس إلى طاقة كهربائية مستمرة (DC)، وهي قلب النظام وتحدد قدرته القصوى.\n2. منظم الشحن (Charge Controller): يتحكم في تدفق الطاقة من الألواح إلى البطاريات لحمايتها من الشحن الزائد والتفريغ العميق، مما يطيل عمر البطارية.\nتصنيف منظمات الشحن:\n• PWM (Pulse Width Modulation): أقل تكلفة وفعال مع أنظمة الجهد المطابق.\n• MPPT (Maximum Power Point Tracking): أكثر كفاءة (يستخرج طاقة أكبر بنسبة 15-30%) ومناسب للأنظمة التي تختلف فيها جهود الألواح عن جهد البطارية.\n3. البطاريات (Batteries): تخزن الطاقة الكهربائية لاستخدامها في الليل أو الأيام الغائمة، ويجب اختيار نوع وسعة البطارية بناءً على الأحمال ووقت التشغيل المطلوب.\n4. الإنفرتر (Inverter): يحول التيار المستمر (DC) من البطاريات إلى تيار متردد (AC) لتشغيل الأجهزة المنزلية. العواكس المتقدمة (Hybrid) يمكنها أيضاً إدارة الشحن وتوزيع الطاقة بين الشبكة والألواح والبطاريات.\n5. أسلاك النظام ومعدات الحماية (Wiring & Safety): ضرورية لسلامة وكفاءة النظام؛ يجب أن تكون الأسلاك والكابلات ذات مقطع مناسب لتقليل فقدان الطاقة وتجنب ارتفاع الحرارة ومقاومة للأشعة فوق البنفسجية (UV)، وتُستخدم المفاتيح والقواطع (Breakers/Fuses) لحماية المكونات من التيارات الزائدة والقصر على جانبي DC وAC.'),
      InstructionTopicItem(cat: 'guide', icon: '🔆', title: 'أنواع الألواح الشمسية', sub: 'الفرق بين الألواح المونو، البولي، وThin Film.', body: '1. الألواح أحادية البلورة (Monocrystalline - Mono): تُعد الأكثر كفاءة (17-22%) والأعلى سعراً، وتتميز بلونها الأسود الداكن ومظهرها المتجانس. الميزات: تتطلب مساحة أقل لتوليد نفس القدرة ولديها أداء حراري أفضل قليلاً (تتأثر بالحرارة بدرجة أقل)، مما يجعلها الخيار الأفضل للأنظمة المنزلية ذات المساحة المحدودة.\n2. الألواح متعددة البلورات (Polycrystalline - Poly): أقل كفاءة وسعراً من المونو (15-17%)، وتتميز بلونها الأزرق ومظهرها غير المتجانس. الميزات: خيار أكثر اقتصادية وتُستخدم في المشاريع الكبيرة حيث تتوفر مساحة واسعة ولا تكون الكفاءة القصوى هي الأولوية الأولى.\n3. الألواح الرقيقة (Thin Film): الأقل كفاءة بين الأنواع الثلاثة (7-13%)، لكنها الأرخص والأكثر مرونة وخفة في الوزن. التطبيق: تُستخدم في التطبيقات الصناعية الكبيرة أو في الأسطح التي لا تتحمل وزناً كبيراً أو في المنتجات الصغيرة نظراً لمرونتها.\nملخص المقارنة بين Mono و Poly: في الوقت الحالي تعتبر الألواح أحادية البلورة (Mono) هي الخيار السائد والأفضل لمعظم الاستخدامات المنزلية والتجارية نظراً لكفاءتها العالية واستغلالها الأمثل للمساحة.'),
      InstructionTopicItem(cat: 'guide', icon: '🔋', title: 'أنواع البطاريات', sub: 'تعرف على الأنواع الشائعة مثل الليثيوم والجل.', body: '1. بطاريات الليثيوم أيون (Lithium-Ion): تتميز بأعلى عمر افتراضي (دورة حياة) وكفاءة عالية، وتتيح لك التفريغ العميق (DoD) حتى 90-100%، وتُعد الأعلى في كثافة الطاقة (خفيفة الوزن وصغيرة الحجم)، لكنها الأعلى سعراً وتتطلب نظام إدارة بطارية (BMS).\n2. بطاريات الجل (Gel): بطاريات محكمة الغلق ولا تحتاج إلى صيانة، مناسبة للتفريغ العميق وتتحمل الحرارة جيداً. يُوصى بالحفاظ على عمق تفريغ لا يتجاوز 50-80% لضمان عمرها الطويل.\n3. بطاريات AGM (Absorbed Glass Mat): نوع آخر من البطاريات محكمة الغلق، أفضل في تقديم تيارات عالية لحظية (كبدء تشغيل المحركات)، ذات مقاومة اهتزازات جيدة وتتحمل التفريغ حتى 50%، ولكنها حساسة للشحن الزائد.\n4. بطاريات الرصاص الحمضية السائلة (Flooded Lead-Acid): النوع التقليدي والأرخص، تحتاج إلى صيانة دورية وإضافة الماء المقطر وتتطلب تهوية جيدة (تطلق غاز الهيدروجين)، ولا تتحمل التفريغ العميق (الحد الأقصى 30-50%) وهي الأثقل والأضخم حجماً.'),
      InstructionTopicItem(cat: 'guide', icon: '🛠️', title: 'طرق صيانة النظام', sub: 'نصائح للحفاظ على كفاءة نظامك الشمسي.', body: '1. تنظيف الألواح (Solar Panels): يجب تنظيف الألواح بانتظام (شهرية في المناطق المغبرة) لإزالة الأوساخ التي تقلل الكفاءة. تنبيه: نظّف الألواح دائماً في الصباح الباكر أو المساء عندما تكون باردة، وتجنب استخدام المنظفات الكيميائية أو أدوات التنظيف الخشنة.\n2. فحص البطاريات (Batteries): للبطاريات التقليدية (Flooded) يجب فحص مستوى الماء المقطر شهرياً وإضافته حسب الحاجة. لجميع الأنواع تأكد من نظافة وإحكام توصيلات الكابلات لتجنب الشرارة وفقدان الطاقة، وحافظ على تهوية جيدة لغرفة البطاريات.\n3. متابعة وموقع الإنفرتر (Inverter): راقب شاشة الإنفرتر لمتابعة الإنتاج اليومي وحالة الشحن وانتبه لأي رسائل خطأ أو تحذيرات لمعالجتها فوراً، وتأكد من أن موقع الإنفرتر جيد التهوية وبعيد عن أشعة الشمس المباشرة للحفاظ على كفاءته.\n4. فحص الأسلاك والتوصيلات: قم بفحص بصري دوري (ربع سنوي) لجميع الأسلاك خاصة الموصلات الخارجية (MC4)، وابحث عن أي تشققات أو تأكل في العزل أو علامات حرق بالقرب من نقاط التوصيل أو داخل الصناديق الكهربائية.\n5. الصيانة الوقائية والفحص الفني (سنوياً): يُوصى باستدعاء فني مؤهل مرة واحدة سنوياً لإجراء فحص شامل يتضمن قياس جهد الألواح للتأكد من أدائها، فحص مكونات الحماية (المفاتيح، القواطع، واقيات الصواعق) والتأكد من سلامتها، والتحقق من صحة إعدادات منظم الشحن والإنفرتر.'),
      InstructionTopicItem(cat: 'guide', icon: '⚡', title: 'مفاهيم أساسية', sub: 'شرح بسيط للجهد، التيار، والقدرة.', body: '1. الجهد (Voltage): يُقاس بالفولت (V)، وهو القوة الدافعة التي تدفع الإلكترونات للتحرك، ويمكن تشبيهه بالضغط في خرطوم المياه.\n2. التيار (Current): يُقاس بالأمبير (A)، وهو كمية الإلكترونات التي تتدفق في الدائرة، ويمكن تشبيهه بحجم تدفق المياه في الخرطوم.\n3. القدرة (Power): تُقاس بالواط (W) أو الكيلوواط (kW)، وهي حاصل ضرب الجهد في التيار (P = V × I)، وتمثل كمية الطاقة التي يمكن استخدامها في لحظة معينة.\n4. الطاقة (Energy): تُقاس بالواط-ساعة (Wh) أو الكيلوواط-ساعة (kWh)، وهي القدرة المستهلكة أو المنتجة خلال فترة زمنية محددة (الطاقة = القدرة × الزمن).\n5. المقاومة (Resistance): تُقاس بالأوم (Ω)، وهي ممانعة المادة لتدفق التيار الكهربائي؛ وفي أنظمة الطاقة الشمسية تؤدي مقاومة الأسلاك إلى فقدان الطاقة (losses) على شكل حرارة، ولذلك يجب اختيار أسلاك ذات مقطع مناسب.\n6. قانون أوم (Ohm&apos;s Law): العلاقة بين الجهد (V) والتيار (I) والمقاومة (R) هي: V = I × R. هذا القانون أساسي لفهم كيفية عمل المكونات في نظامك الشمسي مثل الألواح والعواكس وأجهزة التحكم بالشحن.\n7. التيار المباشر (DC) والتيار المتردد (AC): تنتج الألواح الشمسية تياراً مباشراً (DC) يتدفق في اتجاه واحد، بينما تستخدم الأجهزة المنزلية وشبكة الكهرباء تياراً متردداً (AC) يغير اتجاهه بشكل دوري، ودور العاكس (Inverter) هو تحويل التيار من DC إلى AC.'),
      InstructionTopicItem(cat: 'guide', icon: '🗺️', title: 'خريطة الإشعاع الشمسي', sub: 'كيفية استخدام الخريطة لتقدير إنتاجك.', body: 'خريطة الإشعاع الشمسي (Solar Irradiance Map): أداة حاسمة في تصميم الأنظمة الشمسية، توضح كمية الطاقة الشمسية الكلية التي تسقط على سطح أفقي أو مائل في منطقة جغرافية معينة، وتُقاس عادة بوحدة كيلوواط-ساعة لكل متر مربع في اليوم (kWh/m²/day).\nلماذا هذه الخريطة مهمة لتصميم نظامك؟ القيمة التي توفرها الخريطة تمثل المدخل الأساسي لتقدير إنتاج نظامك اليومي؛ وبدون معرفة هذه القيمة لموقعك لا يمكن تحديد حجم الألواح والبطاريات بدقة لضمان تلبية احتياجك من الكهرباء على مدار العام. المناطق ذات الإشعاع الشمسي العالي تحتاج إلى عدد أقل من الألواح.\nساعات الذروة الشمسية (Peak Sun Hours - PSH): تُترجم قيمة الإشعاع الشمسي (kWh/m²/day) مباشرة إلى عدد ساعات الذروة الشمسية (PSH)، أي عدد الساعات اليومية التي لو كان الإشعاع ثابتاً خلالها عند 1000 واط/م² لأنتج اللوح نفس الطاقة المنتجة فعلياً. مثال: 5.5 PSH للوح 300 واط تعطي حوالي 300 × 5.5 = 1650 واط/ساعة يومياً.\nاختيار القيمة المناسبة للتصميم: لضمان موثوقية النظام خاصة في أنظمة (Off-Grid) المعزولة، يجب استخدام قيمة أقل شهر إنتاجاً (عادة ديسمبر أو يناير) لـ PSH في حسابات التصميم لضمان عمل النظام بكفاءة حتى في أسوأ الظروف الجوية أو أقصر أيام السنة شتاءً.'),
      InstructionTopicItem(cat: 'guide', icon: '❓', title: 'أسئلة وأجوبة شائعة (FAQ)', sub: 'إجابات على أكثر الأسئلة شيوعاً.', body: 'س: كم يعيش النظام الشمسي؟ ج: يمكن للألواح الشمسية أن تدوم لأكثر من 25 سنة مع ضمان أداء يصل إلى 80% من قدرتها الأصلية، والبطاريات تحتاج إلى التغيير كل 5-15 سنة حسب نوعها.\nس: ما هي أفضل زاوية لميلان الألواح؟ ج: تعتمد على خط العرض (Latitude) لموقعك؛ للحصول على أفضل إنتاج سنوي يجب أن تكون الزاوية مساوية لخط العرض.\nس: هل يمكن للنظام العمل في الأيام الغائمة؟ ج: نعم، النظام يعمل ولكنه ينتج طاقة أقل بكثير (10-25% من الإنتاج الطبيعي) لأن الألواح تعتمد على الإضاءة المنتشرة وليست الشمس المباشرة.\nس: هل أحتاج إلى بطاريات إذا كان نظامي متصلاً بالشبكة (On-Grid)؟ ج: لا، في النظام المتصل بالشبكة لا تحتاج عادة لبطاريات بل تستخدم شبكة الكهرباء العامة كمخزن للطاقة (من خلال عداد صافي القياس).\nس: ما هو الفرق بين التيار المباشر (DC) والتيار المتردد (AC)؟ ج: الألواح والبطاريات تنتج تيار DC (يسري باتجاه واحد)، والمنازل والأجهزة تستخدم تيار AC (يغير اتجاهه)، ويتم التحويل بينهما بواسطة العاكس (Inverter).\nس: هل يمكن تركيب الألواح بنفسي؟ ج: يمكن تركيب الألواح والأسلاك البسيطة، لكن يُوصى بشدة بالاستعانة بفني مؤهل لتوصيل العاكس والدارات الكهربائية لضمان السلامة والالتزام بالأكواد المحلية.\nس: ما هو أفضل نوع من الألواح؟ أحادية البلورة (Mono) أم متعددة البلورات (Poly)؟ ج: ألواح أحادية البلورة (Mono) هي الأكثر شيوعاً؛ هي أغلى لكنها أكثر كفاءة وتناسب المساحات المحدودة.\nس: ما هو تأثير الظل على الألواح؟ ج: الظل على لوح واحد يمكن أن يقلل بشكل كبير من إنتاج السلسلة بأكملها حيث يتدفق التيار بأقل قيمة إنتاج في السلسلة (قانون ربط التوالي).\nس: كم مرة يجب تنظيف الألواح؟ ج: يُفضل تنظيفها شهرياً في المناطق المغبرة أو على الأقل كل 3-6 أشهر؛ إذ يمكن أن يقلل الغبار من الكفاءة بنسبة 5-20%.\nس: ما هي حاسبة الأحمال ولماذا هي مهمة؟ ج: هي أداة لحساب الاستهلاك اليومي للطاقة (بالواط-ساعة أو كيلوواط-ساعة) لجميع أجهزتك وهي الخطوة الأولى لتحديد حجم الألواح والبطاريات والعاكس المطلوبين.\nس: متى تكون الألواح في ذروة إنتاجها اليومي؟ ج: تكون في ذروة إنتاجها (أو قريبة منها) عندما تكون الشمس عمودية على الألواح، وعادة ما يكون ذلك بين الساعة 10 صباحاً والساعة 3 مساءً.\nس: ما الفرق بين الأنظمة المعزولة (Off-Grid) والأنظمة المتصلة (On-Grid)؟ ج: المعزولة تستخدم البطاريات وتعمل بشكل مستقل عن الشبكة (مناسبة للمناطق البعيدة)، والمتصلة مرتبطة بشبكة الكهرباء وتعتمد عليها كنسخة احتياطية ولا تحتاج لبطاريات.\nس: ما هو أهم اعتبار عند اختيار العاكس (Inverter)؟ ج: التأكد من أن قدرته (بالواط) أعلى من مجموع ذروة الأحمال التي سيعمل على تشغيلها في آن واحد (خاصة الأجهزة ذات تيار البدء العالي مثل المضخات والثلاجات).\nس: هل يمكن تركيب الألواح على سقف مائل؟ ج: نعم، يتم تركيبها مباشرة على السقف باستخدام حوامل خاصة، وهذا يوفر في تكلفة الهيكل المعدني ويستغل زاوية ميلان السقف.\nس: ما هي نقطة الطاقة القصوى (MPP)؟ ج: هي نقطة الجهد والتيار التي ينتج عندها اللوح أعلى قدرة ممكنة (الواط)، ومنظم الشحن MPPT يعمل على تتبع هذه النقطة لزيادة كفاءة الإنتاج.\nس: ما هو ضمان الألواح النموذجي؟ ج: ضمانان: ضمان المنتج لمدة 10-12 سنة (ضد العيوب الصناعية)، وضمان الأداء لمدة 25 سنة (ضمان بقاء الإنتاج فوق 80%).\nس: ما هي مخاطر العمل على بطاريات الرصاص الحمضية؟ ج: إطلاق غاز الهيدروجين القابل للاشتعال (يتطلب تهوية)، ووجود حمض الكبريتيك المسبب للتآكل؛ يجب العمل في منطقة مفتوحة وارتداء معدات حماية.\nس: هل تؤثر درجة الحرارة العالية على كفاءة الألواح؟ ج: نعم، كفاءة الألواح تنخفض قليلاً مع ارتفاع درجة حرارة اللوح فوق 25 درجة مئوية، وتحتاج الألواح للتهوية لتقليل الحرارة.\nس: ما هو دور منظم الشحن؟ ج: هو صمام الأمان، يمنع البطاريات من الشحن الزائد (Overcharge)، كما يمنع عودة التيار ليلاً من البطارية إلى الألواح (التفريغ العميق).\nس: ما هو عمق التفريغ (DoD) الموصى به؟ ج: يعتمد على النوع؛ يُوصى بـ 30-50% للرصاص الحمضية، و50-80% للجل وAGM، و90-100% لبطاريات الليثيوم للحفاظ على عمر البطارية.\nس: هل يمكن دمج بطاريات مختلفة الأنواع أو الأحجام؟ ج: لا يُوصى بذلك إطلاقاً؛ لضمان التوازن وإطالة العمر الافتراضي يجب أن تكون جميع البطاريات في نفس البنك من نفس النوع والجهد والسعة والحالة.\nس: ما هو الشحن الصافي (Net Metering)؟ ج: هو نظام يسمح لك بتصدير الطاقة الفائضة من نظامك الشمسي إلى شبكة الكهرباء العامة والحصول على رصيد مقابلها في فاتورتك.\nس: لماذا أحتاج إلى عاكس بموجة جيبية نقية (Pure Sine Wave)؟ ج: العاكس ذو الموجة النقية يوفر طاقة مماثلة لشبكة الكهرباء وهو ضروري لتشغيل الأجهزة الحساسة والمحركات (مثل الثلاجات والمكيفات) دون تلف أو ضوضاء.\nس: هل يجب أن تكون الألواح موجهة نحو الشمال أو الجنوب؟ ج: في الكرة الأرضية الشمالية يجب توجيه الألواح نحو الجنوب، وفي الكرة الأرضية الجنوبية يجب توجيهها نحو الشمال لضمان أقصى تعرض للشمس.\nس: ما هو أهم عامل يؤثر على تكلفة النظام؟ ج: أهم عامل هو حجم النظام (بالواط أو الكيلوواط)، وكذلك اختيار مكونات التخزين (البطاريات) التي تعتبر الأغلى عموماً.\nس: هل يمكن أن يسبب النظام الشمسي حريقاً؟ ج: خطر الحريق ضئيل جداً في حال التركيب الصحيح، والأسباب الرئيسية هي التوصيلات الرديئة والأسلاك غير المناسبة التي تؤدي للقصر وارتفاع الحرارة، ويجب استخدام مفاتيح حماية (DC Breakers).'),
      InstructionTopicItem(cat: 'guide', icon: '🛡️', title: 'درجات الحماية IP والتركيب الداخلي والخارجي', sub: 'فهم تصنيف IP (مثل IP65 وIP66) وشجرة أنواع الإنفرتر حسب الاستخدام والبيئة.', body: 'درجة الحماية (Ingress Protection - IP): تحدد مدى مقاومة الجهاز لدخول الأجسام الصلبة والغبار (الرقم الأول 0-6) والسوائل والماء (الرقم الثاني 0-9 و6K). مثال: IP65 / IP66 مناسب للتركيب الخارجي ومقاوم للغبار ونفاثات الماء، بينما IP20 / IP21 مخصص للتركيب الداخلي.\nشجرة أنواع الإنفرتر:\n• 1. حسب جهد البطارية: منخفض الجهد (12V / 24V / 48V) أو عالي الجهد (120V / 240V / 360V وما فوق — يقلل التيار ومقطع الكابل لنفس القدرة).\n• 2. حسب الربط بالشبكة: متصل بالشبكة (On-Grid)، معزول عن الشبكة (Off-Grid)، أو هجين (Hybrid).\n• 3. حسب عدد المراحل: أحادي الطور (Single Phase 220-240V) أو ثلاثي الطور (Three Phase 380-400V).\n• 4. حسب مكان التركيب: داخلي (IP20/IP21) أو خارجي (IP65/IP66).\n• 5. حسب الاستخدام: سكني (Residential)، تجاري وصناعي (Commercial & Industrial)، زراعي مضخات (Pump)، أو محطات كبيرة (Utility Scale).\nإنفرتر الضخ الشمسي (Solar VFD): يُستخدم لتشغيل محركات الغطاسات والمضخات الزراعية (مثل منظومة 20kWp مع محرك غاطس ثلاثي الطور 15kW / 20HP) لتحويل الطاقة الشمسية وتشغيل المضخة بكفاءة.'),
      InstructionTopicItem(cat: 'guide', icon: '🧮', title: 'حساب تيار شحن البطاريات (I_charge)', sub: 'العلاقة بين قدرة الشحن وفولتية النظام وتأثير الهاي فولتاج على التيار.', body: 'لحساب تيار شحن بنك البطاريات نستخدم العلاقة: P_charge = I_charge × V_DC، أي أن I_charge = P_charge / V_DC.\nمثال عملي (قدرة شحن 30,000 واط = 30kW):\n• على نظام 48 فولت: I_charge = 30000W / 48V = 625 Amp (تيار شحن مرتفع جداً).\n• على نظام هاي فولتاج 300 فولت: I_charge = 30000W / 300V = 100 Amp (تيار شحن معقول ومقطع كابل أقل).'),
      InstructionTopicItem(cat: 'connections', icon: '🔗', title: 'توصيل الألواح على التوالي (Series)', sub: 'لرفع الجهد الكلي مع بقاء التيار ثابتاً وتقليل فقد الطاقة في الكابلات.', body: 'عند توصيل الألواح الشمسية على التوالي يُربط الطرف الموجب (+) للوح الأول بالطرف السالب (-) للوح الثاني، مما يؤدي إلى زيادة الجهد الكلي (V) مع بقاء التيار (I) ثابتاً (يساوي تيار اللوح الواحد).\nالمعادلة: الجهد الكلي = مجموع جهود الألواح، والتيار الكلي = تيار اللوح الواحد.\nمزايا الربط على التوالي: (1) تقليل فقد الطاقة (Power Loss) في الكابلات نتيجة انخفاض التيار مما يسمح بأسلاك أرفع وأطول، (2) مطابقة منظمات الشحن MPPT والعواكس ذات جهود الدخل الأعلى.\nملاحظة هامة — تأثير الظل (Shading): في الربط على التوالي إذا تعرض لوح واحد للظل الجزئي أو الأوساخ فإن التيار الكلي للسلسلة ينخفض ليتساوى مع تيار اللوح الأضعف، لذا يجب تجنب الظلال تماماً.'),
      InstructionTopicItem(cat: 'connections', icon: '⚡', title: 'توصيل الألواح على التوازي (Parallel)', sub: 'لرفع التيار الكلي مع بقاء الجهد ثابتاً وملاءمة أنظمة الجهد المنخفض.', body: 'في التوصيل على التوازي تُربط جميع الأطراف الموجبة (+) معاً وجميع الأطراف السالبة (-) معاً، مما يؤدي إلى زيادة التيار الكلي (I) مع بقاء الجهد (V) ثابتاً (يساوي جهد اللوح الواحد).\nالمعادلة: الجهد الكلي = جهد اللوح الواحد، والتيار الكلي = مجموع تيارات الألواح.\nمتى نستخدم الربط على التوازي؟ يُستخدم في الأنظمة الصغيرة أو المتوسطة ذات الجهد المنخفض (12V أو 24V) أو مع منظم شحن PWM الذي يتطلب تطابق جهد الألواح والبطاريات.\nملاحظات السلامة والكفاءة: (1) يجب أن تكون الألواح الموصولة على التوازي متطابقة في الجهد والتيار والنوع، (2) نظراً لارتفاع التيار الكلي يجب استخدام أسلاك سميكة ووسائل حماية مناسبة.'),
      InstructionTopicItem(cat: 'connections', icon: '🔀', title: 'التوصيل المختلط (Series-Parallel)', sub: 'مزيج لملاءمة الجهد والتيار معاً عبر سلاسل متوالية موصولة على التوازي.', body: 'يجمع التوصيل المختلط بين التوالي والتوازي؛ حيث تُوصل الألواح في مجموعات متسلسلة لرفع الجهد ثم تُوصل هذه المجموعات مع بعضها على التوازي لزيادة التيار والقدرة الكلية.\nمثال: 3 سلاسل، كل سلسلة بها 4 ألواح (بجهد 10V وتيار 9A):\n• الجهد الكلي = 40V (4 ألواح × 10V)\n• التيار الكلي = 27A (3 سلاسل × 9A)\nملاحظات مهمة في الربط المختلط: (1) التوازن الإلزامي: يجب أن تكون جميع السلاسل المربوطة على التوازي متطابقة في عدد ونوع الألواح، (2) مطابقة المنظم/الإنفرتر: تأكد من أن الجهد الناتج يقع ضمن نطاق دخل MPPT أو الإنفرتر.'),
      InstructionTopicItem(cat: 'connections', icon: '🔋', title: 'طرق ربط البطاريات (توالي / توازي / مختلط)', sub: 'أثر التوالي والتوازي والمختلط على جهد وسعة بنك البطاريات وتوازن البطاريات واحتياطات السلامة.', body: 'يتم توصيل البطاريات بنفس طرق توصيل الألواح، ولكل طريقة أثرها على جهد وسعة بنك البطاريات:\n1. التوصيل على التوالي (Series): يتم توصيل الطرف الموجب بآخر سالب. يزيد الجهد الكلي مع بقاء السعة ثابتة؛ مثلاً: بطاريتان 12V 100Ah على التوالي ستعطي نظاماً بجهد 24V وسعة 100Ah. الميزة: يسمح بالحصول على جهد أعلى مما يقلل من فقدان الطاقة في الأسلاك (باستخدام أسلاك أرفع).\n2. التوصيل على التوازي (Parallel): يتم ربط كل الأطراف الموجبة معاً والسالبة معاً. يزيد السعة الكلية مع بقاء الجهد ثابتاً؛ مثلاً: بطاريتان 12V 100Ah على التوازي ستعطي نظاماً بجهد 12V وسعة 200Ah. الميزة: زيادة السعة الكلية مما يوفر وقتاً أطول لتشغيل الأحمال.\n3. التوصيل المختلط (Series-Parallel): يُستخدم للحصول على جهد وسعة أعلى في نفس الوقت؛ مثلاً لتكوين نظام 24V 200Ah من أربع بطاريات 12V 100Ah يتم ربط مجموعتين على التوالي ثم يتم توصيل المجموعتين ببعضهما على التوازي.\nملاحظة هامة: توازن البطاريات (Balancing)\nلضمان أقصى عمر للبطاريات وكفاءة النظام يجب أن تكون جميع البطاريات المستخدمة في نفس البنك:\n• من نفس النوع والمصنع، ويفضل أن تكون من نفس الدفعة.\n• بنفس العمر وحالة الشحن تقريباً عند التوصيل.\n• في أنظمة الليثيوم يجب استخدام نظام إدارة البطارية (BMS) لضمان شحن وتفريغ متساوٍ بين الخلايا (Balancing).\n🚨 احتياطات السلامة عند الربط: استخدم أسلاك توصيل سميكة ومناسبة للتيار العالي المتوقع، وارتدِ معدات الحماية (مثل القفازات والنظارات) عند العمل، وقم دائماً بفصل مصدر الطاقة (الألواح والعاكس) قبل البدء في توصيل أو تعديل البطاريات لتجنب خطر القصر أو الصدمة.'),
      InstructionTopicItem(cat: 'connections', icon: '🔄', title: 'ربط النظام مع الإنفرتر (العاكس)', sub: 'أنواع العواكس، اختيار القدرة وتيار البدء (Surge Power)، وسلامة التركيب.', body: 'يعد الإنفرتر (Inverter) قلب النظام لتحويل التيار المستمر (DC) القادم من الألواح أو البطاريات إلى تيار متردد (AC) لتشغيل الأحمال الكهربائية.\nأنواع العواكس الشائعة: (1) عاكس الموجة الجيبية النقية (Pure Sine Wave) للأجهزة الحساسة كالثلاجات والمكيفات والمحركات، (2) عاكس الموجة الجيبية المعدلة (Modified Sine Wave) للأحمال البسيطة غير الحساسة، (3) عاكس الشبكة (Grid-Tied Inverter) للربط المباشر بالشبكة.\nاختيار القدرة وتيار البدء (Surge Power): يُنصح بأن تكون قدرة العاكس أكبر بنسبة 20-25% من أقصى الأحمال المتزامنة، مع مراعاة قدرة التحمل اللحظية (Surge Capacity) للمحركات والمضخات والثلاجات.\nالسلامة وموقع التركيب: ركّب العاكس في مكان جيد التهوية وبعيد عن أشعة الشمس المباشرة، واحرص على التأريض الجيد (Grounding) لحماية الأشخاص والمعدات.'),
      InstructionTopicItem(cat: 'connections', icon: '🔌', title: 'النظام المنفصل عن الشبكة (Off-Grid)', sub: 'نظام مستقل تماماً عن الشبكة العامة يعتمد على البطاريات للتخزين.', body: 'النظام المنفصل عن الشبكة (Off-Grid): نظام مستقل تماماً عن الشبكة الكهربائية العامة، يعتمد بشكل أساسي على البطاريات لتخزين الطاقة المنتجة من الألواح الشمسية لاستخدامها في الليل أو في الأيام الغائمة، ويُستخدم في المناطق النائية التي لا تصلها شبكة الكهرباء أو حيث تكون الشبكة غير موثوقة.\nالمكونات الأساسية للنظام المنفصل: الألواح الشمسية (Panels) لإنتاج DC، البطاريات (Batteries) لتخزين الطاقة، منظم الشحن (Charge Controller) لحماية البطاريات، والعاكس (Inverter) لتحويل DC إلى AC.\n✅ مزايا النظام المنفصل: الاستقلالية الكاملة عن الشبكة، الحل المناسب للمواقع النائية، وحماية البيئة بالاعتماد على طاقة نظيفة ومستدامة 100%.\n❌ تحديات النظام المنفصل: التكلفة الأولية العالية بسبب بنك البطاريات، الحاجة للصيانة والفحص الدوري، ومحدودية الطاقة التي تتطلب ترشيد الاستهلاك.'),
      InstructionTopicItem(cat: 'connections', icon: '🌐', title: 'النظام المتصل بالشبكة (On-Grid) وصافي القياس', sub: 'آلية الربط بالشبكة العامة، Anti-islanding، صافي القياس (Net Metering)، والمزايا والتحديات.', body: 'النظام المتصل بالشبكة (On-Grid): نظام شمسي يتم ربطه مباشرة بالشبكة الكهربائية العامة. لا يحتوي هذا النظام عادة على بطاريات تخزين، بل يتم توجيه الطاقة المنتجة مباشرة إلى الشبكة مما يقلل من فاتورة الكهرباء.\nملاحظة أمان: في حالة انقطاع الكهرباء عن الشبكة يتوقف النظام عن العمل فوراً (Anti-islanding) كإجراء أمان لحماية عمال الصيانة.\nالمكونات الأساسية للنظام المتصل: يتميز ببساطته نسبياً؛ ويتكون من: الألواح الشمسية (Panels) لإنتاج الطاقة (DC)، عاكس الشبكة (Grid-Tied Inverter) الذي يحول DC إلى AC ويقوم بمطابقة تردد الشبكة وجهدها، وعداد صافي القياس (Net Meter) وهو عداد ثنائي الاتجاه يسجل الطاقة المسحوبة والمصدرة للشبكة.\nما هو صافي القياس (Net Metering)؟\nهو الآلية التي تسمح للمستخدم ببيع الطاقة الفائضة عن حاجته للشبكة والحصول على رصيد مقابلها؛ في الأساس تصبح الشبكة هي (البطارية الافتراضية) للنظام مما يلغي الحاجة للتخزين الفيزيائي للبطاريات.\n✅ المزايا: تكلفة أقل (الإلغاء الكلي لتكاليف البطاريات وصيانتها واستبدالها)، كفاءة أعلى (انتقال الطاقة مباشرة من الألواح للاستخدام أو للشبكة دون خسائر شحن/تفريغ البطارية)، وبساطة التركيب مع متطلبات صيانة أقل.\n❌ التحديات: الاعتماد على الشبكة (لا يوفر طاقة احتياطية عند انقطاع الشبكة)، والتنظيم الحكومي (يتطلب موافقة وتصاريح للربط بالشبكة العامة).'),
  ];

  @override
  Widget build(BuildContext context) {
    if (_selectedTopic != null) {
      final t = _selectedTopic!;
      return Scaffold(
        appBar: AppBar(
          title: Text('${t.icon} ${t.title}'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () => setState(() => _selectedTopic = null),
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
                    Text(
                      t.sub,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF2E8B57)),
                    ),
                    const Divider(height: 18),
                    SelectableText(
                      t.body,
                      style: const TextStyle(fontSize: 14, height: 1.75),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() => _selectedTopic = null),
                        icon: const Icon(Icons.list),
                        label: const Text('العودة إلى قائمة التعليمات'),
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

    final filtered = _topics.where((item) => item.cat == _selectedCat).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('تعليمات وإرشادات')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('📖 الدليل')),
                    selected: _selectedCat == 'guide',
                    onSelected: (_) => setState(() => _selectedCat = 'guide'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('🔌 التوصيلات')),
                    selected: _selectedCat == 'connections',
                    onSelected: (_) => setState(() => _selectedCat = 'connections'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final item = filtered[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(item.icon, style: const TextStyle(fontSize: 18)),
                    ),
                    title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(item.sub, maxLines: 2, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.chevron_left),
                    onTap: () => setState(() => _selectedTopic = item),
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
