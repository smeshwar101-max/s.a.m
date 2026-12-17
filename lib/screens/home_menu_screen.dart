import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../models/study_models.dart';
import '../widgets/menu_tile_data.dart';
import 'app_settings_screen.dart';
import 'factory_solar_calc_screen.dart';
import 'home_solar_calc_screen.dart';
import 'instructions_screen.dart';
import 'pump_solar_calc_screen.dart';
import 'saved_studies_screen.dart';
import 'store_invoice_screen.dart';

class SamEnergyNativeApp extends StatelessWidget {
  const SamEnergyNativeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: samPrefs,
      builder: (context, _) {
        final dark = samPrefs.isDarkMode;
        return MaterialApp(
          title: 'سام إنرجي | Sam Energy',
          debugShowCheckedModeBanner: false,
          themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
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
        );
      },
    );
  }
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
          MenuTileData(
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
          MenuTileData(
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
          MenuTileData(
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
          MenuTileData(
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
          MenuTileData(
            icon: Icons.history_rounded,
            title: 'سجل الدراسات',
            subtitle: 'عدد الدراسات المحفوظة: $studiesCount',
            color: const Color(0xFF1F4E5F),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SavedStudiesScreen()),
            ),
          ),
          MenuTileData(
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
