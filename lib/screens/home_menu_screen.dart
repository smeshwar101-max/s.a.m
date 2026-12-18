import 'package:flutter/material.dart';
import '../controllers/app_preferences_controller.dart';
import '../models/study_models.dart';
import '../widgets/menu_tile_data.dart';
import 'app_settings_screen.dart';
import 'factory_solar_calc_screen.dart';
import 'home_solar_calc_screen.dart';
import 'instructions_screen.dart';
import 'pump_solar_calc_screen.dart';
import 'sam_login_screen.dart';
import 'saved_studies_screen.dart';
import 'store_invoice_screen.dart';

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
      SnackBar(
        content: Text(
          samPrefs.isEnglish
              ? 'Study saved locally'
              : 'تم احتساب وحفظ الدراسة محلياً في سجل الدراسات',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: samPrefs,
      builder: (context, _) {
        final isEn = samPrefs.isEnglish;
        final studiesCount = samPrefs.savedStudies.length;
        final lastRecord = samPrefs.savedStudies.isNotEmpty ? samPrefs.savedStudies.first : null;
        final lastSummary = lastRecord?.summary ?? '';
        final lastEstUsd = lastRecord?.estUsd ?? 0;

        final tiles = [
          MenuTileData(
            icon: Icons.home_rounded,
            title: isEn ? 'Home Solar' : 'المنظومة المنزلية',
            subtitle: isEn ? 'Panels, inverter, batteries, cables' : 'الألواح، الإنفرتر، البطاريات، والكابلات',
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
            title: isEn ? 'Factories & Workshops' : 'المصانع والورش',
            subtitle: isEn ? 'Motor loads (HP), inverter, feeder cable' : 'أحمال المحركات (HP)، الإنفرتر، وكابل التغذية',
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
            title: isEn ? 'Solar Water Pumps' : 'الغطاسات ورفع المياه',
            subtitle: isEn ? 'Pump power, impellers, TDH, pipes' : 'قدرة الغطاس، المراوح، TDH، والأنابيب',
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
            title: isEn ? 'Stores & Invoice' : 'متاجر المنظومات والفاتورة',
            subtitle: isEn ? 'Stores, sections, cart & purchase invoice' : 'المتاجر، الأقسام، السلة، وفاتورة الشراء',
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
            title: isEn ? 'Saved Studies' : 'سجل الدراسات',
            subtitle: isEn ? 'Saved studies: $studiesCount' : 'عدد الدراسات المحفوظة: $studiesCount',
            color: const Color(0xFF1F4E5F),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SavedStudiesScreen()),
            ),
          ),
          MenuTileData(
            icon: Icons.menu_book_rounded,
            title: isEn ? 'Guide & Wiring' : 'تعليمات وإرشادات',
            subtitle: isEn ? 'System parts, DoD, wiring guide' : 'مكونات المنظومة، عمق التفريغ، والتوصيلات',
            color: const Color(0xFF256D49),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InstructionsScreen()),
            ),
          ),
        ];

        return Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(82),
            child: AppBar(
              toolbarHeight: 82,
              backgroundColor: const Color(0xFF0D3B46),
              foregroundColor: Colors.white,
              title: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/sam_energy_logo.png',
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'SAM Calc',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          samPrefs.greetingText,
                          style: const TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_outline_rounded),
                  tooltip: isEn ? 'Login' : 'الدخول',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SamLoginScreen(navigateToHomeOnSuccess: true)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.settings_rounded),
                  tooltip: isEn ? 'Settings' : 'الإعدادات',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AppSettingsScreen()),
                  ),
                ),
              ],
            ),
          ),
          body: GridView.builder(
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
        );
      },
    );
  }
}
