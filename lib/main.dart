import 'package:flutter/material.dart';

void main() => runApp(const SamEnergyApp());

class SamEnergyApp extends StatelessWidget {
  const SamEnergyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حاسبه المنظومة الشمسية سام انرجي',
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
      home: const SamHomeMenuScreen(),
    );
  }
}

class SavedStudyRecord {
  final String id;
  final String type;
  final String title;
  final String details;
  final String dateStr;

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

class SamAppState {
  static final SamAppState instance = SamAppState._internal();
  SamAppState._internal();

  final List<SavedStudyRecord> studies = [];
  final List<InvoiceLineItem> invoiceItems = [];
  String lastClientName = '';
  bool lastWithInstall = true;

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
}

/// قائمة منسدلة تختفي فوراً عند اختيار العنصر المطلوب
class InstantCloseDropdownField extends StatelessWidget {
  final String label;
  final String hintText;
  final String? value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;
  final bool isRequired;

  const InstantCloseDropdownField({
    super.key,
    required this.label,
    required this.hintText,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isRequired = true,
  });

  void _openPickerSheet(BuildContext context) {
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return Directionality(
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
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0D3B46),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const Divider(),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(sheetCtx).size.height * 0.55,
                    ),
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
                            style: TextStyle(
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                              color: const Color(0xFF132A31),
                              fontSize: 14.5,
                            ),
                            child: item.child,
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle, color: Color(0xFF2E8B57))
                              : null,
                          onTap: () => Navigator.of(sheetCtx).pop(item.value),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).then((selectedVal) {
      if (selectedVal != null) {
        onChanged(selectedVal);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    String displayText = hintText;
    if (value != null) {
      for (final it in items) {
        if (it.value == value) {
          if (it.child is Text) {
            displayText = (it.child as Text).data ?? hintText;
          }
          break;
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF0D3B46),
                ),
              ),
            ),
            if (isRequired)
              const Text(
                ' *',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.w900),
              ),
          ],
        ),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: () => _openPickerSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: value == null && isRequired ? const Color(0xFFCBD5E1) : const Color(0xFF2E8B57),
                width: 1.5,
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
    this.saveLabel = 'حفظ الدراسة',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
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

Widget buildSamBrandHeader() {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [Color(0xFFFFFFFF), Color(0xFFF2F8F5), Color(0xFFFEFAF0)],
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
      ),
      border: Border(bottom: BorderSide(color: Color(0xFFD5E6E0), width: 1.5)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            children: const [
              Text(
                'حاسبه المنظومة الشمسية سام انرجي',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46)),
              ),
              SizedBox(height: 2),
              Text(
                'Sam Energy • سام انرجي',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF2E8B57)),
              ),
              SizedBox(height: 3),
              Text(
                'المنظومات الشمسية • الغطاسات ورفع المياه • المتجر الذكي • تعليمات وإرشادات',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: Color(0xFF586F76), fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFF0D3B46),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFF5B014), width: 2),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.wb_sunny, color: Color(0xFFF7B71D), size: 26),
              Text('SAM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11)),
            ],
          ),
        ),
      ],
    ),
  );
}

/// الواجهة الرئيسية: تم إزالة حاسبة الكابلات وإضافة أيقونة «تعليمات»
class SamHomeMenuScreen extends StatelessWidget {
  const SamHomeMenuScreen({super.key});

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final cards = [
      ('🏠', 'المنظومة المنزلية', () => _navigateTo(context, const HomeSolarScreen())),
      ('🏭', 'المصانع والورش', () => _navigateTo(context, const FactorySolarScreen())),
      ('💧', 'الغطاسات ورفع المياه', () => _navigateTo(context, const WaterPumpScreen())),
      ('🏪', 'متاجر المنظومات الشمسية', () => _navigateTo(context, const SamStoreScreen())),
      ('📂', 'سجل الدراسات', () => _navigateTo(context, const StudiesHistoryScreen())),
      ('📘', 'تعليمات', () => _navigateTo(context, const SamInstructionsScreen())),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            buildSamBrandHeader(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: GridView.builder(
                  itemCount: cards.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.15,
                  ),
                  itemBuilder: (ctx, i) {
                    final item = cards[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: item.$3,
                      child: Container(
                        decoration: BoxDecoration(
                          color: i == 0 ? const Color(0xFF0D3B46) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: i == 0 ? const Color(0xFFF5B014) : const Color(0xFFD5E3DF),
                            width: 1.6,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(item.$1, style: const TextStyle(fontSize: 30)),
                            const SizedBox(height: 8),
                            Text(
                              item.$2,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: i == 0 ? Colors.white : const Color(0xFF0D3B46),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شاشة «تعليمات» وتضم تبويبين (الدليل / التوصيلات) مع جميع الأيقونات والرسومات التوضيحية والمحتوى المنقح
class InstructionTopic {
  final String id;
  final String category; // 'guide' or 'connections'
  final String title;
  final String subtitle;
  final IconData icon;
  final String? diagramType; // 'series', 'parallel', 'mixed', 'batteries', 'inverter', 'ongrid', 'offgrid'
  final List<InstructionBlock> blocks;

  const InstructionTopic({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.diagramType,
    required this.blocks,
  });
}

class InstructionBlock {
  final String? heading;
  final Color? headingColor;
  final String body;
  final bool isFormula;

  const InstructionBlock({
    this.heading,
    this.headingColor,
    required this.body,
    this.isFormula = false,
  });
}

class SamInstructionsScreen extends StatelessWidget {
  const SamInstructionsScreen({super.key});

  static const List<InstructionTopic> allTopics = [
    // ==================== قسم الدليل (7 مواضيع) ====================
    InstructionTopic(
      id: 'components',
      category: 'guide',
      title: 'مكونات النظام الشمسي',
      subtitle: 'تعرف على الأجزاء الأساسية لأي نظام شمسي ومنظمات الشحن والحماية.',
      icon: Icons.solar_power,
      blocks: [
        InstructionBlock(
          heading: '1. الألواح الشمسية (Solar Panels)',
          body: 'تقوم بتحويل ضوء الشمس إلى طاقة كهربائية مستمرة (DC). تمثل قلب النظام وتحدد قدرته القصوى.',
        ),
        InstructionBlock(
          heading: '2. منظم الشحن (Charge Controller)',
          body: 'يتحكم في تدفق الطاقة من الألواح إلى البطاريات لحمايتها من الشحن الزائد والتفريغ العميق، مما يطيل عمر البطارية.',
        ),
        InstructionBlock(
          heading: 'تصنيف منظمات الشحن',
          headingColor: Color(0xFF2E8B57),
          body: '• PWM (Pulse Width Modulation): أقل تكلفة وفعال مع أنظمة الجهد المتطابق.\n• MPPT (Maximum Power Point Tracking): أكثر كفاءة (يستخرج طاقة أكبر بنسبة 15%–30%) ومناسب للأنظمة التي تختلف فيها جهود الألواح عن جهد البطارية.',
        ),
        InstructionBlock(
          heading: '3. البطاريات (Batteries)',
          body: 'تخزن الطاقة الكهربائية لاستخدامها في الليل أو الأيام الغائمة. يجب اختيار نوع وسعة البطارية بناءً على الأحمال وساعات التشغيل المطلوبة.',
        ),
        InstructionBlock(
          heading: '4. الإنفرتر / العاكس (Inverter)',
          body: 'يحوّل التيار المستمر (DC) من البطاريات إلى تيار متردد (AC) لتشغيل الأجهزة المنزلية.\nملاحظة: العواكس الهجينة المتقدمة (Hybrid) يمكنها أيضاً إدارة الشحن وتوزيع الطاقة بين الشبكة والألواح والبطاريات.',
        ),
        InstructionBlock(
          heading: '5. أسلاك النظام ومعدات الحماية (Wiring & Safety)',
          body: '• الأسلاك والكابلات: يجب أن تكون ذات مقطع مناسب لتقليل فقدان الطاقة وتجنب ارتفاع الحرارة، ومقاومة للأشعة فوق البنفسجية (UV).\n• المفاتيح والقواطع (Breakers / Fuses): تستخدم لحماية المكونات من التيارات الزائدة والقصر، ويجب تركيبها على جانبي التيار المستمر (DC) والمتردد (AC).',
        ),
      ],
    ),
    InstructionTopic(
      id: 'panels_types',
      category: 'guide',
      title: 'أنواع الألواح الشمسية',
      subtitle: 'الفرق بين الألواح المونو (Mono) والبولي (Poly) والألواح الرقيقة (Thin Film).',
      icon: Icons.grid_view,
      blocks: [
        InstructionBlock(
          heading: '1. الألواح أحادية البلورة (Monocrystalline - Mono)',
          body: 'تُعد هذه الألواح الأكثر كفاءة (17%–22%) والأعلى سعراً، وتتميز بلونها الأسود الداكن ومظهرها المتجانس.\nالميزات: تتطلب مساحة أقل لتوليد نفس القدرة، ولديها أداء حراري أفضل (تتأثر بالحرارة بدرجة أقل) مما يجعلها الخيار الأفضل للأنظمة المنزلية ذات المساحة المحدودة.',
        ),
        InstructionBlock(
          heading: '2. الألواح متعددة البلورات (Polycrystalline - Poly)',
          body: 'أقل كفاءة وسعراً من ألواح المونو (15%–17%)، وتتميز بلونها الأزرق ومظهرها غير المتجانس.\nالميزات: خيار اقتصادي وتُستخدم في المشاريع الكبيرة حيث تتوفر مساحة واسعة ولا تكون الكفاءة القصوى هي الأولوية الأولى.',
        ),
        InstructionBlock(
          heading: '3. الألواح الرقيقة (Thin Film)',
          body: 'الأقل كفاءة بين الأنواع الثلاثة (7%–13%)، لكنها الأرخص والأكثر مرونة وخفة في الوزن.\nالتطبيق: تُستخدم في التطبيقات الصناعية الكبيرة أو في الأسطح التي لا تتحمل وزناً كبيراً.',
        ),
        InstructionBlock(
          heading: 'ملخص المقارنة بين Mono و Poly',
          headingColor: Color(0xFFD97706),
          body: 'تُعتبر الألواح أحادية البلورة (Mono) الخيار السائد والأفضل لمعظم الاستخدامات المنزلية والتجارية نظراً لكفاءتها العالية واستغلالها الأمثل للمساحة.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'battery_types',
      category: 'guide',
      title: 'أنواع البطاريات',
      subtitle: 'تعرف على الأنواع الشائعة مثل الليثيوم والجل و AGM والبطاريات السائلة.',
      icon: Icons.battery_charging_full,
      blocks: [
        InstructionBlock(
          heading: '1. بطاريات الليثيوم أيون (Lithium-Ion / LiFePO4)',
          body: 'تتميز بأعلى عمر افتراضي (دورات شحن طويلة) وكفاءة عالية. تتيح التفريغ العميق (DoD) حتى 85%–95%، وتُعتبر الأعلى في كثافة الطاقة (خفيفة الوزن وصغيرة الحجم)، لكنها الأعلى سعراً وتتطلب نظام إدارة بطارية (BMS).',
        ),
        InstructionBlock(
          heading: '2. بطاريات الجل (Gel)',
          body: 'بطاريات محكمة الغلق ولا تحتاج إلى صيانة دورية، مناسبة للتفريغ العميق، وتتحمل الحرارة جيداً. يوصى بالحفاظ على عمق تفريغ لا يتجاوز 50% لضمان عمرها الطويل.',
        ),
        InstructionBlock(
          heading: '3. بطاريات AGM (Absorbed Glass Mat)',
          body: 'بطاريات محكمة الغلق، أفضل في تقديم تيارات عالية لحظية (كبدء تشغيل المحركات). مقاومة للاهتزازات وتتحمل التفريغ حتى 50%، ولكنها حساسة للشحن الزائد.',
        ),
        InstructionBlock(
          heading: '4. بطاريات الرصاص الحمضية السائلة (Flooded Lead-Acid)',
          body: 'النوع التقليدي والأرخص. تحتاج إلى صيانة دورية وإضافة الماء المقطر، وتتطلب تهوية جيدة (تطلق غاز الهيدروجين)، ولا تتحمل التفريغ العميق (الحد الأقصى 30%–50%)، وهي الأثقل والأضخم حجماً.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'maintenance',
      category: 'guide',
      title: 'طرق صيانة النظام الشمسي',
      subtitle: 'نصائح للحفاظ على كفاءة نظامك الشمسي وإطالة عمر مكوناته.',
      icon: Icons.build_circle,
      blocks: [
        InstructionBlock(
          heading: '1. تنظيف الألواح (Solar Panels)',
          body: 'يجب تنظيف الألواح بانتظام (شهرياً في المناطق المغبرة) لإزالة الأوساخ التي تقلل الكفاءة.\nتنبيه: نظّف الألواح دائماً في الصباح الباكر أو المساء عندما تكون باردة، وتجنب استخدام المنظفات الكيميائية أو أدوات التنظيف الخشنة.',
        ),
        InstructionBlock(
          heading: '2. فحص البطاريات (Batteries)',
          body: 'للبطاريات التقليدية السائلة (Flooded)، يجب فحص مستوى الماء المقطر شهرياً وإضافته حسب الحاجة. لجميع الأنواع، تأكد من نظافة وإحكام توصيلات الكابلات لتجنب الشرارة وفقدان الطاقة، وحافظ على تهوية جيدة لغرفة البطاريات.',
        ),
        InstructionBlock(
          heading: '3. متابعة وموقع الإنفرتر (Inverter)',
          body: 'راقب شاشة الإنفرتر لمتابعة الإنتاج اليومي وحالة الشحن. انتبه لأي رسائل خطأ أو تحذيرات لمعالجتها فوراً، وتأكد من أن موقع الإنفرتر جيد التهوية وبعيد عن أشعة الشمس المباشرة للحفاظ على كفاءته.',
        ),
        InstructionBlock(
          heading: '4. فحص الأسلاك والتوصيلات',
          body: 'قم بفحص بصري دوري (ربع سنوي) لجميع الأسلاك، خاصة الموصلات الخارجية (MC4). ابحث عن أي تشققات أو تآكل في العزل أو علامات حرق بالقرب من نقاط التوصيل أو داخل الصناديق الكهربائية.',
        ),
        InstructionBlock(
          heading: '5. الصيانة الوقائية والفحص الفني (سنوياً)',
          body: 'يوصى باستدعاء فني مؤهل مرة واحدة سنوياً لإجراء فحص شامل يتضمن:\n• قياس جهد الألواح للتأكد من أدائها.\n• فحص مكونات الحماية (المفاتيح، القواطع، واقيات الصواعق) والتأكد من سلامتها.\n• التحقق من صحة إعدادات منظم الشحن والإنفرتر.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'concepts',
      category: 'guide',
      title: 'مفاهيم أساسية',
      subtitle: 'شرح بسيط للجهد، التيار، القدرة، الطاقة، وقانون أوم.',
      icon: Icons.flash_on,
      blocks: [
        InstructionBlock(
          heading: '1. الجهد (Voltage - V)',
          body: 'يقاس بالفولت (V)، وهو القوة الدافعة التي تدفع الإلكترونات للتحرك. يمكن تشبيهه بالضغط في خرطوم المياه.',
        ),
        InstructionBlock(
          heading: '2. التيار (Current - A)',
          body: 'يقاس بالأمبير (A)، وهو كمية الإلكترونات التي تتدفق في الدائرة. يمكن تشبيهه بحجم تدفق المياه في الخرطوم.',
        ),
        InstructionBlock(
          heading: '3. القدرة (Power - W / kW)',
          body: 'تقاس بالواط (W) أو الكيلوواط (kW)، وهي حاصل ضرب الجهد في التيار (P = V × I)، وتمثل كمية الطاقة التي يمكن استخدامها في لحظة معينة.',
        ),
        InstructionBlock(
          heading: '4. الطاقة (Energy - Wh / kWh)',
          body: 'تقاس بالواط-ساعة (Wh) أو الكيلوواط-ساعة (kWh)، وهي القدرة المستهلكة أو المنتجة خلال فترة زمنية محددة (الطاقة = القدرة × الزمن).',
        ),
        InstructionBlock(
          heading: '5. المقاومة (Resistance - Ω)',
          body: 'تقاس بالأوم (Ω)، وهي ممانعة المادة لتدفق التيار الكهربائي. في أنظمة الطاقة الشمسية تؤدي مقاومة الأسلاك إلى فقدان الطاقة على شكل حرارة، ولذلك يجب اختيار أسلاك ذات مقطع مناسب.',
        ),
        InstructionBlock(
          heading: '6. قانون أوم (Ohm’s Law)',
          body: 'ينص على أن العلاقة بين الجهد (V)، والتيار (I)، والمقاومة (R) هي: V = I × R. هذا القانون أساسي لفهم كيفية عمل الألواح والعواكس وأجهزة التحكم بالشحن.',
        ),
        InstructionBlock(
          heading: '7. التيار المباشر (DC) والتيار المتردد (AC)',
          body: 'تنتج الألواح الشمسية تياراً مباشراً (DC) يتدفق في اتجاه واحد، بينما تستخدم الأجهزة المنزلية وشبكة الكهرباء تياراً متردداً (AC) يغير اتجاهه بشكل دوري. دور الإنفرتر هو تحويل التيار من DC إلى AC.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'irradiance',
      category: 'guide',
      title: 'خريطة الإشعاع الشمسي',
      subtitle: 'كيفية استخدام خريطة الإشعاع وساعات الذروة (PSH) لتقدير الإنتاج.',
      icon: Icons.wb_sunny,
      blocks: [
        InstructionBlock(
          heading: 'خريطة الإشعاع الشمسي (Solar Irradiance Map)',
          body: 'هي أداة حاسمة في تصميم الأنظمة الشمسية توضح كمية الطاقة الشمسية الكلية التي تسقط على سطح أفقي أو مائل في منطقة جغرافية معينة، وتقاس عادةً بوحدة كيلوواط-ساعة لكل متر مربع في اليوم (kWh/m²/day).',
        ),
        InstructionBlock(
          heading: 'لماذا هذه الخريطة مهمة لتصميم نظامك؟',
          headingColor: Color(0xFF2E8B57),
          body: 'القيمة التي توفرها الخريطة تمثل المدخل الأساسي لتقدير إنتاج نظامك اليومي. بدون معرفة هذه القيمة لموقعك، لا يمكن تحديد حجم الألواح والبطاريات بدقة لضمان تلبية احتياجك من الكهرباء على مدار العام. المناطق ذات الإشعاع الشمسي العالي تحتاج إلى عدد أقل من الألواح.',
        ),
        InstructionBlock(
          heading: 'ساعات الذروة الشمسية (Peak Sun Hours - PSH)',
          headingColor: Color(0xFFD97706),
          body: 'يتم ترجمة قيمة الإشعاع الشمسي (kWh/m²/day) مباشرة إلى عدد ساعات الذروة الشمسية (PSH). هذا المفهوم يمثل عدد الساعات اليومية التي لو كان الإشعاع الشمسي ثابتاً خلالها عند 1000 واط/م² لأنتج اللوح نفس كمية الطاقة الكلية المنتجة فعلياً على مدار اليوم.\nمثال: إذا قرأت من الخريطة 5.5 kWh/m²/day، فهذا يعني أن لديك 5.5 ساعة PSH؛ أي أن لوحك الذي قدرته 300 واط سينتج يومياً حوالي: (300 واط × 5.5 ساعة) = 1650 واط-ساعة.',
        ),
        InstructionBlock(
          heading: 'اختيار القيمة المناسبة للتصميم',
          body: 'لضمان موثوقية النظام، خاصة في أنظمة (Off-Grid) المعزولة، يُنصح باستخدام قيمة أقل شهر إنتاجاً (عادةً ديسمبر أو يناير) لـ PSH في حسابات التصميم لضمان عمل النظام بكفاءة حتى في أقصر أيام السنة شتاءً.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'faq',
      category: 'guide',
      title: 'أسئلة وأجوبة شائعة (FAQ)',
      subtitle: 'إجابات على أكثر الأسئلة شيوعاً حول تصميم وتشغيل الأنظمة الشمسية.',
      icon: Icons.question_answer,
      blocks: [
        InstructionBlock(
          heading: '1. ما هو الهدف من حساب ساعات الذروة (PSH)؟',
          body: 'لتقدير الإنتاج اليومي للألواح الشمسية بناءً على الإشعاع الشمسي في الموقع.',
        ),
        InstructionBlock(
          heading: '2. لماذا يُضاف هامش أمان عند اختيار قدرة الإنفرتر؟',
          body: 'لاستيعاب الأحمال اللحظية وتيارات البدء العالية (Surge Current) خصوصاً عند تشغيل الثلاجات والمكيفات والمضخات والغطاسات.',
        ),
        InstructionBlock(
          heading: '3. ما الفرق بين بدء التشغيل المباشر (DOL) وبادئ الحركة الناعم / مغير السرعة (VFD)؟',
          body: 'يسبب التشغيل المباشر (DOL) تيار إقلاع مرتفعاً جداً يصل إلى 3 أضعاف القدرة الاسمية، بينما يرفع (VFD) التردد والجهد تدريجياً فيقلل تيار البدء ويحمي المحرك والإنفرتر.',
        ),
        InstructionBlock(
          heading: '4. ما هو عمق التفريغ (DoD) الموصى به للبطاريات؟',
          body: 'في بطاريات الليثيوم يصل إلى 85%–90%، أما في بطاريات الجل والرصاص الحمضية فيُوصى بألا يتجاوز 50% لإطالة عمر البطارية.',
        ),
        InstructionBlock(
          heading: '5. هل يمكن دمج بطاريات مختلفة الأنواع أو السعات في بنك واحد؟',
          body: 'لا يُنصح بذلك مطلقاً؛ يجب أن تكون جميع البطاريات في البنك من نفس النوع والسعة والعمر والجهد لضمان التوازن ومنع تلفها.',
        ),
        InstructionBlock(
          heading: '6. لماذا نختار منظم شحن MPPT بدلاً من PWM في الأنظمة المتوسطة والكبيرة؟',
          body: 'لأن تقنية MPPT تتبع نقطة القدرة القصوى وتستخلص طاقة أعلى بنسبة 15% إلى 30% وتسمح بربط الألواح على التوالي بجهد أعلى وكابلات أقل فقداً.',
        ),
      ],
    ),

    // ==================== قسم التوصيلات (7 مواضيع + رسومات مخططات التوصيل) ====================
    InstructionTopic(
      id: 'series_panels',
      category: 'connections',
      title: 'توصيل الألواح على التوالي (Series)',
      subtitle: 'لرفع الجهد الكلي (V) مع بقاء التيار (A) ثابتاً.',
      icon: Icons.linear_scale,
      diagramType: 'series',
      blocks: [
        InstructionBlock(
          body: 'عند توصيل الألواح الشمسية على التوالي، يتم ربط الطرف الموجب (+) للوح الأول بالطرف السالب (-) للوح الثاني، وهكذا. هذا النوع من التوصيل يؤدي إلى زيادة الجهد الكلي (V) للنظام مع بقاء التيار (I) ثابتاً (يساوي تيار اللوح الواحد).',
        ),
        InstructionBlock(
          body: 'المعادلة: الجهد الكلي = مجموع جهود الألواح، والتيار الكلي = تيار اللوح الواحد.',
          isFormula: true,
        ),
        InstructionBlock(
          heading: 'مزايا الربط على التوالي (Series)',
          headingColor: Color(0xFF2E8B57),
          body: '1. تقليل فقد الطاقة: عند زيادة الجهد ينخفض التيار، وبالتالي تقل نسبة فقد الطاقة في الكابلات (Power Loss)، مما يسمح باستخدام أسلاك أرفع وأطول.\n2. مطابقة MPPT: هو الخيار الأمثل لمنظمات الشحن MPPT والعواكس الحديثة التي تعمل بجهود دخل مرتفعة (مثل 150V إلى 500V).',
        ),
        InstructionBlock(
          heading: 'ملاحظة خطيرة: تأثير الظل (Shading)',
          headingColor: Color(0xFFDC2626),
          body: 'في الربط على التوالي، إذا تعرض لوح واحد للظل الجزئي أو الأوساخ، فإن التيار الكلي للسلسلة بأكملها ينخفض ليساوي تيار اللوح الأضعف. يجب التأكد من خلو جميع الألواح من الظل.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'parallel_panels',
      category: 'connections',
      title: 'توصيل الألواح على التوازي (Parallel)',
      subtitle: 'لرفع التيار الكلي (A) مع بقاء الجهد (V) ثابتاً.',
      icon: Icons.view_stream,
      diagramType: 'parallel',
      blocks: [
        InstructionBlock(
          body: 'في هذا النوع من التوصيل، يتم ربط جميع الأطراف الموجبة (+) للألواح معاً، وجميع الأطراف السالبة (-) معاً. يؤدي هذا إلى زيادة التيار الكلي (I) للنظام مع بقاء الجهد (V) ثابتاً (يساوي جهد اللوح الواحد).',
        ),
        InstructionBlock(
          body: 'المعادلة: الجهد الكلي = جهد اللوح الواحد، والتيار الكلي = مجموع تيارات الألواح.',
          isFormula: true,
        ),
        InstructionBlock(
          heading: 'متى نستخدم الربط على التوازي؟',
          headingColor: Color(0xFF2E8B57),
          body: 'يُستخدم عادةً في الأنظمة الصغيرة أو المتوسطة التي تعتمد على:\n• الجهد المنخفض: لملاءمة أنظمة البطاريات ذات الجهد 12V أو 24V.\n• منظم شحن PWM: هذا النوع من المنظمات يتطلب تطابق جهد الألواح والبطاريات.',
        ),
        InstructionBlock(
          heading: 'ملاحظات هامة للسلامة والكفاءة',
          headingColor: Color(0xFFDC2626),
          body: '1. مطابقة الألواح: يجب أن تكون جميع الألواح الموصولة على التوازي متطابقة في النوع والمواصفات (الجهد والتيار) لضمان التوزيع المتساوي للتيار.\n2. التيار العالي: نظراً لزيادة التيار الكلي، يجب استخدام أسلاك توصيل سميكة (مقطع عرضي كبير) تتحمل التيار العالي، ووضع فيوزات/قواطع مناسبة للحماية.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'mixed_panels',
      category: 'connections',
      title: 'التوصيل المختلط (Series-Parallel)',
      subtitle: 'مزيج لملاءمة الجهد والتيار معاً في الأنظمة المتوسطة والكبيرة.',
      icon: Icons.hub,
      diagramType: 'mixed',
      blocks: [
        InstructionBlock(
          body: 'هذا النوع من الربط يجمع بين التوصيل على التوالي والتوازي. يتم توصيل الألواح في مجموعات متسلسلة لرفع الجهد (لتلبية متطلبات الإنفرتر أو منظم الشحن MPPT)، ثم يتم توصيل هذه المجموعات مع بعضها على التوازي لزيادة التيار (لزيادة القدرة الكلية للنظام).',
        ),
        InstructionBlock(
          heading: 'كيفية الحساب:',
          body: '• الجهد الكلي (V Total): هو جهد سلسلة واحدة (الربط على التوالي).\n• التيار الكلي (I Total): هو مجموع التيارات لجميع السلاسل الموصولة على التوازي.\nمثال: 3 سلاسل، كل سلسلة بها 4 ألواح (بجهد 10V وتيار 9A):\nالجهد الكلي = 40V (4 ألواح × 10V)\nالتيار الكلي = 27A (3 سلاسل × 9A)',
          isFormula: true,
        ),
        InstructionBlock(
          heading: 'ملاحظات هامة في الربط المختلط:',
          headingColor: Color(0xFF0D3B46),
          body: '1. التوازن الإلزامي: يجب أن تكون جميع السلاسل التي تربطها على التوازي متطابقة تماماً في عدد ونوع الألواح لضمان توازن تدفق التيار وتجنب خسائر الكفاءة.\n2. مطابقة المنظم / الإنفرتر: تأكد أن الجهد الناتج عن الربط على التوالي يقع ضمن نطاق جهد الإدخال الأمثل لمنظم الشحن MPPT أو الإنفرتر.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'battery_wiring',
      category: 'connections',
      title: 'طرق ربط البطاريات',
      subtitle: 'تسلسل / توازي / مختلط، وتوازن البطاريات (Balancing) واحتياطات السلامة.',
      icon: Icons.battery_std,
      diagramType: 'batteries',
      blocks: [
        InstructionBlock(
          body: 'يتم توصيل البطاريات بنفس طرق توصيل الألواح، ولكل طريقة أثرها على جهد وسعة بنك البطاريات:',
        ),
        InstructionBlock(
          heading: '1. التوصيل على التوالي (Series)',
          body: 'يتم توصيل الطرف الموجب بآخر سالب، فيزيد الجهد الكلي مع بقاء السعة ثابتة. مثلاً: بطاريتان 12V 100Ah على التوالي تعطيان نظاماً بجهد 24V وسعة 100Ah.\nالميزة: يسمح بالحصول على جهد أعلى مما يقلل فقدان الطاقة في الأسلاك.',
        ),
        InstructionBlock(
          heading: '2. التوصيل على التوازي (Parallel)',
          body: 'يتم ربط كل الأطراف الموجبة معاً والسالبة معاً، فيزيد السعة الكلية مع بقاء الجهد ثابتاً. مثلاً: بطاريتان 12V 100Ah على التوازي تعطيان نظاماً بجهد 12V وسعة 200Ah.\nالميزة: زيادة السعة الكلية، مما يوفر وقتاً أطول لتشغيل الأحمال.',
        ),
        InstructionBlock(
          heading: '3. التوصيل المختلط (Series-Parallel)',
          body: 'يُستخدم للحصول على جهد وسعة أعلى في نفس الوقت؛ مثلاً لتكوين نظام 24V 200Ah من أربع بطاريات 12V 100Ah، يتم ربط مجموعتين على التوالي ثم توصيل المجموعتين ببعضهما على التوازي.',
        ),
        InstructionBlock(
          heading: 'ملاحظة هامة: توازن البطاريات (Balancing)',
          headingColor: Color(0xFFD97706),
          body: 'لضمان أقصى عمر للبطاريات وكفاءة النظام، يجب أن تكون جميع البطاريات المستخدمة في نفس البنك:\n• من نفس النوع والمصنع ويفضل من نفس الدفعة.\n• بنفس العمر وحالة الشحن تقريباً عند التوصيل.\n• في أنظمة الليثيوم يجب استخدام نظام إدارة البطارية (BMS) لضمان شحن وتفريغ متساوٍ بين الخلايا.',
        ),
        InstructionBlock(
          heading: '🚨 احتياطات السلامة عند الربط',
          headingColor: Color(0xFFDC2626),
          body: '• استخدم أسلاك توصيل سميكة ومناسبة للتيار العالي المتوقع.\n• ارتدِ معدات الحماية (القفازات والنظارات) عند العمل.\n• قم دائماً بفصل مصدر الطاقة (الألواح والعاكس) قبل البدء في توصيل أو تعديل البطاريات لتجنب خطر القصر أو الصدمة.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'inverter_wiring',
      category: 'connections',
      title: 'ربط النظام مع الإنفرتر (العاكس)',
      subtitle: 'أنواع العواكس، اختيار القدرة وتيار البدء (Surge Power)، والسلامة والتأريض.',
      icon: Icons.electrical_services,
      blocks: [
        InstructionBlock(
          body: 'يُعد الإنفرتر (Inverter) قلب النظام الشمسي، ووظيفته الأساسية تحويل التيار المستمر (DC) القادم من الألواح الشمسية أو البطاريات إلى تيار متردد (AC) لتشغيل الأجهزة الكهربائية المنزلية.',
        ),
        InstructionBlock(
          heading: 'أنواع العواكس الشائعة',
          headingColor: Color(0xFF2E8B57),
          body: '1. عاكس الموجة الجيبية النقية (Pure Sine Wave): يوفر جودة كهرباء مماثلة للشبكة العامة وهو ضروري لتشغيل الأجهزة الحساسة (مثل الثلاجات والمكيفات والمحركات).\n2. عاكس الموجة الجيبية المعدلة (Modified Sine Wave): أقل تكلفة ويناسب الأجهزة البسيطة وغير الحساسة (مثل الإضاءة)، ولا يُنصح به للأجهزة الإلكترونية المعقدة.\n3. عاكس الشبكة (Grid-Tied Inverter): يُستخدم في أنظمة On-Grid حيث يربط النظام مباشرة بالشبكة العامة.',
        ),
        InstructionBlock(
          heading: 'اختيار القدرة وتيار البدء (Surge Power)',
          body: 'يجب أن تكون قدرة العاكس (بالواط) أكبر بنسبة 20%–25% من مجموع أقصى الأحمال التي ستعمل في نفس الوقت.\nملاحظة هامة: الأجهزة التي تحتوي على محركات (مثل المضخات والثلاجات) تتطلب تيار بدء (Surge Current) مرتفعاً عند التشغيل؛ تأكد من أن العاكس لديه قدرة تحمل قصوى (Surge Capacity) كافية للتعامل مع هذا التيار لفترة وجيزة.',
        ),
        InstructionBlock(
          heading: 'السلامة وموقع التركيب',
          headingColor: Color(0xFFDC2626),
          body: '1. التهوية: يجب تركيب العاكس في مكان جيد التهوية وبعيد عن أشعة الشمس المباشرة، حيث تولد العواكس حرارة كبيرة أثناء التشغيل.\n2. التأريض (Grounding): يُعد توصيل العاكس بنظام تأريض جيد أمراً حاسماً لسلامة المستخدم وحماية المعدات من الصواعق والقصور الكهربائي.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'ongrid_system',
      category: 'connections',
      title: 'النظام المتصل بالشبكة (On-Grid)',
      subtitle: 'يشرح الفكرة الأساسية لربط النظام بالشبكة وصافي القياس (Net Metering).',
      icon: Icons.settings_input_component,
      blocks: [
        InstructionBlock(
          body: 'النظام المتصل بالشبكة هو نظام شمسي يتم ربطه مباشرة بالشبكة الكهربائية العامة. لا يحتوي هذا النظام عادةً على بطاريات تخزين، بل يتم توجيه الطاقة المنتجة مباشرة إلى الشبكة مما يقلل من فاتورة الكهرباء.\nملاحظة أمان: في حالة انقطاع الكهرباء عن الشبكة، يتوقف النظام عن العمل فوراً (Anti-islanding) كإجراء أمان لحماية عمال الصيانة.',
        ),
        InstructionBlock(
          heading: 'المكونات الأساسية للنظام المتصل',
          body: '• الألواح الشمسية (Panels): لإنتاج الطاقة (DC).\n• عاكس الشبكة (Grid-Tied Inverter): يحول DC إلى AC ويقوم بمطابقة تردد الشبكة وجهدها.\n• عداد صافي القياس (Net Meter): عداد ثنائي الاتجاه يسجل الطاقة المسحوبة والمصدرة للشبكة.',
        ),
        InstructionBlock(
          heading: 'ما هو صافي القياس (Net Metering)؟',
          headingColor: Color(0xFF2E8B57),
          body: 'هو الآلية التي تسمح للمستخدم ببيع الطاقة الفائضة عن حاجته للشبكة والحصول على رصيد مقابلها. في الأساس، تصبح الشبكة هي «البطارية الافتراضية» للنظام، مما يلغي الحاجة للتخزين الفيزيائي للبطاريات.',
        ),
        InstructionBlock(
          heading: '✅ المزايا والتحديات ❌',
          body: '✅ المزايا:\n• تكلفة أقل: الإلغاء الكلي لتكاليف البطاريات وصيانتها واستبدالها.\n• كفاءة أعلى: الطاقة تنتقل مباشرة من الألواح للاستخدام أو للشبكة دون خسائر شحن وتفريغ.\n• بساطة التركيب ومتطلبات صيانة أقل.\n\n❌ التحديات:\n• الاعتماد على الشبكة: لا يوفر طاقة احتياطية عند انقطاع الشبكة.\n• التنظيم الحكومي: يتطلب موافقة وتصاريح للربط بالشبكة العامة.',
        ),
      ],
    ),
    InstructionTopic(
      id: 'offgrid_connections',
      category: 'connections',
      title: 'النظام المنفصل عن الشبكة (Off-Grid)',
      subtitle: 'يوضح طريقة عمل النظام المستقل مع البطاريات ومكوناته ومزاياه.',
      icon: Icons.offline_bolt,
      blocks: [
        InstructionBlock(
          body: 'النظام المنفصل عن الشبكة هو نظام مستقل تماماً عن الشبكة الكهربائية العامة. يعتمد هذا النظام بشكل أساسي على البطاريات لتخزين الطاقة المنتجة من الألواح الشمسية لاستخدامها في الليل أو في الأيام الغائمة، ويُستخدم في المناطق النائية أو حيث تكون الشبكة غير موثوقة.',
        ),
        InstructionBlock(
          heading: 'المكونات الأساسية للنظام المنفصل',
          body: 'يختلف نظام Off-Grid عن نظام On-Grid بوجود مكونين إضافيين أساسيين هما:\n• الألواح الشمسية (Panels): لإنتاج الطاقة (DC).\n• البطاريات (Batteries): لتخزين الطاقة، وهي الجزء الأكثر تكلفة والأقصر عمراً.\n• منظم الشحن (Charge Controller): لحماية البطاريات من الشحن والتفريغ الزائد.\n• الإنفرتر / العاكس (Inverter): لتحويل طاقة البطارية (DC) إلى تيار متردد (AC) للاستخدام المنزلي.',
        ),
        InstructionBlock(
          heading: '✅ مزايا النظام المنفصل (Off-Grid)',
          headingColor: Color(0xFF2E8B57),
          body: '• الاستقلالية الكاملة: عدم الاعتماد على شركة الكهرباء أو تقلبات الشبكة.\n• التطبيق في المناطق النائية: الحل الوحيد للمواقع التي يصعب الوصول إليها كهربائياً.\n• حماية البيئة: الاعتماد على مصدر طاقة نظيف ومستدام بنسبة 100%.',
        ),
        InstructionBlock(
          heading: '❌ تحديات النظام المنفصل (Off-Grid)',
          headingColor: Color(0xFFDC2626),
          body: '• التكلفة الأولية العالية: بسبب الضرورة لوجود بنك بطاريات مناسب.\n• الصيانة الدورية: تتطلب البطاريات صيانة وفحصاً دورياً.\n• محدودية الطاقة: يجب على المستخدم ترشيد استهلاكه لضمان عدم نفاد طاقة البطاريات في فترات الغياب الشمسي الطويلة.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final guideTopics = allTopics.where((t) => t.category == 'guide').toList();
    final connTopics = allTopics.where((t) => t.category == 'connections').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: const Color(0xFF0D3B46),
          foregroundColor: Colors.white,
          title: const Text('📘 تعليمات وإرشادات الطاقة الشمسية', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          bottom: const TabBar(
            indicatorColor: Color(0xFFF5B014),
            indicatorWeight: 3.5,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            tabs: [
              Tab(icon: Icon(Icons.menu_book), text: 'الدليل'),
              Tab(icon: Icon(Icons.cable), text: 'التوصيلات'),
            ],
          ),
        ),
        bottomNavigationBar: BottomScreenActionsBar(
          onBack: () => Navigator.of(context).pop(),
        ),
        body: TabBarView(
          children: [
            _buildTopicsList(context, guideTopics),
            _buildTopicsList(context, connTopics),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicsList(BuildContext context, List<InstructionTopic> items) {
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: items.length,
      itemBuilder: (ctx, i) {
        final t = items[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          color: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF1E3A5F), width: 1.2),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF1D4ED8),
              foregroundColor: Colors.white,
              child: Icon(t.icon),
            ),
            title: Text(
              t.title,
              style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white, fontSize: 14.5),
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                t.subtitle,
                style: const TextStyle(fontSize: 12.5, color: Color(0xFFCBD5E1)),
              ),
            ),
            trailing: const Icon(Icons.arrow_forward, color: Colors.white70, size: 20),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => InstructionDetailScreen(topic: t)),
            ),
          ),
        );
      },
    );
  }
}

class InstructionDetailScreen extends StatelessWidget {
  final InstructionTopic topic;
  const InstructionDetailScreen({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        title: Text(topic.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      ),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD2DFE3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  topic.title,
                  style: const TextStyle(fontSize: 17.5, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46)),
                ),
                const SizedBox(height: 6),
                Text(
                  topic.subtitle,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF2E8B57), fontWeight: FontWeight.w700),
                ),
                if (topic.diagramType != null) ...[
                  const SizedBox(height: 14),
                  WiringDiagramCard(type: topic.diagramType!),
                ],
                const Divider(height: 22),
                ...topic.blocks.map((b) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (b.heading != null) ...[
                          Text(
                            b.heading!,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: b.headingColor ?? const Color(0xFF0D3B46),
                            ),
                          ),
                          const SizedBox(height: 5),
                        ],
                        Container(
                          padding: b.isFormula ? const EdgeInsets.all(10) : EdgeInsets.zero,
                          decoration: b.isFormula
                              ? BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: const Color(0xFFCBD5E1)),
                                )
                              : null,
                          child: Text(
                            b.body,
                            style: TextStyle(
                              fontSize: 13.8,
                              height: 1.6,
                              fontWeight: b.isFormula ? FontWeight.w700 : FontWeight.w500,
                              color: const Color(0xFF1E293B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// رسومات توضيحية هندسية مدمجة لمخططات التوصيل (توالي، توازي، مختلط، بطاريات)
class WiringDiagramCard extends StatelessWidget {
  final String type;
  const WiringDiagramCard({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    String caption = '';
    if (type == 'series') caption = 'مخطط التوصيل على التوالي (Series): جمع الجهد (V) وثبات التيار (A)';
    if (type == 'parallel') caption = 'مخطط التوصيل على التوازي (Parallel): جمع التيار (A) وثبات الجهد (V)';
    if (type == 'mixed') caption = 'مخطط التوصيل المختلط (Series-Parallel): سلاسل توالي مربوطة على التوازي';
    if (type == 'batteries') caption = 'مخطط ربط البطاريات (Series / Parallel / Mixed)';

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 135,
            width: double.infinity,
            child: CustomPaint(painter: _WiringDiagramPainter(type)),
          ),
          if (caption.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF0D3B46)),
            ),
          ],
        ],
      ),
    );
  }
}

class _WiringDiagramPainter extends CustomPainter {
  final String type;
  _WiringDiagramPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    final panelFill = Paint()..color = const Color(0xFF1E3A8A);
    final panelBorder = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final posLine = Paint()
      ..color = const Color(0xFFDC2626)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final negLine = Paint()
      ..color = const Color(0xFF111827)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final w = size.width;
    final h = size.height;

    if (type == 'series' || type == 'parallel') {
      const count = 3;
      final boxW = w * 0.18;
      final boxH = h * 0.56;
      final gap = (w - (count * boxW)) / (count + 1);
      final topY = h * 0.16;

      for (int i = 0; i < count; i++) {
        final x = gap + i * (boxW + gap);
        final rect = Rect.fromLTWH(x, topY, boxW, boxH);
        canvas.drawRect(rect, panelFill);
        canvas.drawRect(rect, panelBorder);
        // Grid lines inside panel
        canvas.drawLine(Offset(x + boxW / 2, topY), Offset(x + boxW / 2, topY + boxH), Paint()..color = Colors.white38..strokeWidth = 1);
        canvas.drawLine(Offset(x, topY + boxH / 2), Offset(x + boxW, topY + boxH / 2), Paint()..color = Colors.white38..strokeWidth = 1);
      }

      if (type == 'series') {
        // Connect + of panel i to - of panel i+1
        for (int i = 0; i < count - 1; i++) {
          final x1 = gap + i * (boxW + gap) + boxW * 0.75;
          final x2 = gap + (i + 1) * (boxW + gap) + boxW * 0.25;
          final yB = topY + boxH;
          canvas.drawLine(Offset(x1, yB), Offset(x1, yB + 14), posLine);
          canvas.drawLine(Offset(x1, yB + 14), Offset(x2, yB + 14), negLine);
          canvas.drawLine(Offset(x2, yB + 14), Offset(x2, yB), negLine);
        }
        // Output leads
        final firstX = gap + boxW * 0.25;
        final lastX = gap + (count - 1) * (boxW + gap) + boxW * 0.75;
        final yB = topY + boxH;
        canvas.drawLine(Offset(firstX, yB), Offset(firstX, h - 10), negLine);
        canvas.drawLine(Offset(lastX, yB), Offset(lastX, h - 10), posLine);
      } else {
        // Parallel: top red bus and bottom black bus
        final busTop = topY - 12;
        final busBot = topY + boxH + 14;
        final firstX = gap + boxW * 0.3;
        final lastX = gap + (count - 1) * (boxW + gap) + boxW * 0.7;
        canvas.drawLine(Offset(firstX, busTop), Offset(lastX + 18, busTop), posLine);
        canvas.drawLine(Offset(firstX, busBot), Offset(lastX + 18, busBot), negLine);
        for (int i = 0; i < count; i++) {
          final px = gap + i * (boxW + gap) + boxW * 0.3;
          final nx = gap + i * (boxW + gap) + boxW * 0.7;
          canvas.drawLine(Offset(px, topY), Offset(px, busTop), posLine);
          canvas.drawLine(Offset(nx, topY + boxH), Offset(nx, busBot), negLine);
        }
      }
    } else if (type == 'mixed') {
      // 2 series strings in parallel
      final boxW = w * 0.16;
      final boxH = h * 0.32;
      for (int row = 0; row < 2; row++) {
        final y = row == 0 ? 12.0 : h * 0.56;
        for (int col = 0; col < 3; col++) {
          final x = w * 0.14 + col * (boxW + 18);
          final rect = Rect.fromLTWH(x, y, boxW, boxH);
          canvas.drawRect(rect, panelFill);
          canvas.drawRect(rect, panelBorder);
          if (col < 2) {
            canvas.drawLine(Offset(x + boxW, y + boxH / 2), Offset(x + boxW + 18, y + boxH / 2), posLine);
          }
        }
      }
      // Parallel bus on right
      final busX = w * 0.14 + 3 * (boxW + 18) - 10;
      canvas.drawLine(Offset(busX, 12 + boxH / 2), Offset(busX, h * 0.56 + boxH / 2), posLine);
    } else {
      // Batteries diagram
      final batPaint = Paint()..color = const Color(0xFFE2E8F0);
      final boxW = w * 0.17;
      final boxH = h * 0.34;
      for (int r = 0; r < 2; r++) {
        final y = r == 0 ? 14.0 : h * 0.54;
        for (int c = 0; c < 3; c++) {
          final x = w * 0.12 + c * (boxW + 18);
          final rect = Rect.fromLTWH(x, y, boxW, boxH);
          canvas.drawRect(rect, batPaint);
          canvas.drawRect(rect, panelBorder);
          if (c < 2) {
            canvas.drawLine(Offset(x + boxW, y + boxH / 2), Offset(x + boxW + 18, y + boxH / 2), negLine);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _WiringDiagramPainter oldDelegate) => oldDelegate.type != type;
}

class HomeDeviceEntry {
  final String id;
  final String name;
  final String icon;
  final double watts;
  final int qty;
  final double dayHrs;
  final double nightHrs;

  HomeDeviceEntry({
    required this.id,
    required this.name,
    required this.icon,
    required this.watts,
    required this.qty,
    required this.dayHrs,
    required this.nightHrs,
  });
}

class HomeSolarScreen extends StatefulWidget {
  const HomeSolarScreen({super.key});
  @override
  State<HomeSolarScreen> createState() => _HomeSolarScreenState();
}

class _HomeSolarScreenState extends State<HomeSolarScreen> {
  String? _psh;
  String? _battery;
  String? _sysVolt;
  String? _panelW;
  String? _pvMetal;
  String? _batMetal;

  final _pvDistCtrl = TextEditingController();
  final _batDistCtrl = TextEditingController();

  final List<HomeDeviceEntry> _presetCatalog = [
    HomeDeviceEntry(id: 'led', name: 'إنارة LED منزلية (مجموعة)', icon: '💡', watts: 120, qty: 1, dayHrs: 2, nightHrs: 6),
    HomeDeviceEntry(id: 'tv', name: 'شاشة تلفزيون 43 بوصة + ريسيفر', icon: '📺', watts: 110, qty: 1, dayHrs: 3, nightHrs: 5),
    HomeDeviceEntry(id: 'fridge', name: 'ثلاجة منزلية انفرتر', icon: '🧊', watts: 150, qty: 1, dayHrs: 10, nightHrs: 10),
    HomeDeviceEntry(id: 'ac', name: 'مكيف انفرتر 1.5 طن', icon: '❄️', watts: 1200, qty: 1, dayHrs: 5, nightHrs: 3),
    HomeDeviceEntry(id: 'washer', name: 'غسالة ملابس أوتوماتيك', icon: '🧺', watts: 500, qty: 1, dayHrs: 1.5, nightHrs: 0),
    HomeDeviceEntry(id: 'pump', name: 'مضخة ماء منزلية 1 حصان', icon: '💧', watts: 750, qty: 1, dayHrs: 1, nightHrs: 0),
  ];

  final List<HomeDeviceEntry> _selectedDevices = [];
  Map<String, dynamic>? _calcOutput;
  String _lastSummary = '';
  int _customCounter = 1;

  void _togglePreset(HomeDeviceEntry preset, bool checked) {
    setState(() {
      if (checked) {
        if (!_selectedDevices.any((e) => e.id == preset.id)) {
          _selectedDevices.add(
            HomeDeviceEntry(
              id: preset.id, name: preset.name, icon: preset.icon,
              watts: preset.watts, qty: preset.qty, dayHrs: preset.dayHrs, nightHrs: preset.nightHrs,
            ),
          );
        }
      } else {
        _selectedDevices.removeWhere((e) => e.id == preset.id);
      }
    });
  }

  void _addCustomDevice() {
    setState(() {
      _selectedDevices.add(
        HomeDeviceEntry(
          id: 'custom_${_customCounter++}',
          name: 'جهاز كهربائي جديد $_customCounter',
          icon: '🔌', watts: 100, qty: 1, dayHrs: 2, nightHrs: 2,
        ),
      );
    });
  }

  int _calcCableMm2(double amps, double dist, double volt, String metal, double dropPct) {
    const stdSizes = [2.5, 4.0, 6.0, 10.0, 16.0, 25.0, 35.0, 50.0, 70.0, 95.0, 120.0, 150.0, 185.0, 240.0];
    final rho = metal == 'copper' ? 0.0175 : 0.0283;
    final maxDropV = volt * (dropPct / 100.0);
    final exact = (2.0 * dist * amps * rho) / (maxDropV <= 0.1 ? 0.1 : maxDropV);
    for (final s in stdSizes) {
      if (s >= exact) return s.toInt();
    }
    return 240;
  }

  void _calculate() {
    final pvDist = double.tryParse(_pvDistCtrl.text.trim());
    final batDist = double.tryParse(_batDistCtrl.text.trim());

    if (_psh == null ||
        _battery == null ||
        _sysVolt == null ||
        _panelW == null ||
        _pvMetal == null ||
        _batMetal == null ||
        pvDist == null ||
        pvDist <= 0 ||
        batDist == null ||
        batDist <= 0 ||
        _selectedDevices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى تعبئة جميع الحقول الإجبارية وتحديد جهاز واحد على الأقل قبل الحساب.')),
      );
      return;
    }

    final psh = double.parse(_psh!);
    final panelWatts = double.parse(_panelW!);
    double dayWh = 0, nightWh = 0, peakW = 0;

    for (final d in _selectedDevices) {
      if (d.watts <= 0 || d.qty <= 0 || d.dayHrs < 0 || d.nightHrs < 0) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى إدخال قيم صحيحة للأجهزة.')));
        return;
      }
      dayWh += d.watts * d.qty * d.dayHrs;
      nightWh += d.watts * d.qty * d.nightHrs;
      peakW += d.watts * d.qty;
    }

    final totalWh = dayWh + nightWh;
    final panelsCount = (((totalWh / psh) * 1.25) / panelWatts).ceil().clamp(1, 9999);
    final actualPvKw = (panelsCount * panelWatts) / 1000.0;
    final invKva = (((peakW * 1.3) / 1000.0) * 2).ceil() / 2.0;
    final resolvedVolt = _sysVolt == 'auto' ? (invKva >= 5 ? 48 : (invKva >= 2 ? 24 : 12)) : int.parse(_sysVolt!);

    final isLithium = _battery!.startsWith('lithium');
    final dod = isLithium ? 0.85 : 0.50;
    final reqBatKwh = nightWh / (1000.0 * dod * 0.92);
    final reqBatAh = (reqBatKwh * 1000.0) / resolvedVolt;

    int batUnits = 1;
    String batLabel = _battery!;
    double unitBatPrice = 750;
    if (isLithium) {
      final cap = double.tryParse(_battery!.replaceAll('lithium_', '').replaceAll('kwh', '')) ?? 5;
      batUnits = (reqBatKwh / cap).ceil().clamp(1, 100);
      batLabel = 'بطارية ليثيوم $cap kWh';
      unitBatPrice = cap == 2.5 ? 420 : (cap == 5 ? 750 : (cap == 10 ? 1400 : 2050));
    } else {
      final capAh = double.tryParse(_battery!.replaceAll('tubular_', '').replaceAll('ah', '')) ?? 200;
      final strings = (reqBatAh / capAh).ceil().clamp(1, 50);
      batUnits = strings * (resolvedVolt / 12).round().clamp(1, 4);
      batLabel = 'بطارية أنبوبية / جل $capAh Ah (12V)';
      unitBatPrice = capAh == 100 ? 125 : (capAh == 150 ? 170 : (capAh == 200 ? 215 : 265));
    }

    final pvCabMm2 = _calcCableMm2((actualPvKw * 1000) / (resolvedVolt == 48 ? 120 : 60), pvDist, resolvedVolt == 48 ? 120 : 60, _pvMetal!, 2.0);
    final batCabMm2 = _calcCableMm2((invKva * 1000) / resolvedVolt, batDist, resolvedVolt.toDouble(), _batMetal!, 1.5);
    final pvMetalAr = _pvMetal == 'copper' ? 'نحاس' : 'ألمنيوم';
    final batMetalAr = _batMetal == 'copper' ? 'نحاس' : 'ألمنيوم';

    SamAppState.instance.invoiceItems
      ..clear()
      ..add(InvoiceLineItem(name: 'ألواح شمسية (${panelWatts.toInt()}W)', qty: panelsCount, unitPrice: (panelWatts * 0.145).roundToDouble()))
      ..add(InvoiceLineItem(name: 'إنفرتر (${invKva.toStringAsFixed(1)} kVA)', qty: 1, unitPrice: (invKva * 95).roundToDouble()))
      ..add(InvoiceLineItem(name: batLabel, qty: batUnits, unitPrice: unitBatPrice))
      ..add(InvoiceLineItem(name: 'كابل ألواح $pvCabMm2 mm² ($pvMetalAr)', qty: pvDist.round().clamp(1, 5000), unitPrice: 1.5))
      ..add(InvoiceLineItem(name: 'كابل بطاريات $batCabMm2 mm² ($batMetalAr)', qty: batDist.round().clamp(1, 5000), unitPrice: 7.0));

    _lastSummary =
      'الألواح: $panelsCount × ${panelWatts.toInt()}W (${actualPvKw.toStringAsFixed(2)} kWp)\n'
      'الإنفرتر: ${invKva.toStringAsFixed(1)} kVA | الفولتية: ${resolvedVolt}V\n'
      'البطاريات: ${reqBatKwh.toStringAsFixed(2)} kWh (${reqBatAh.round()} Ah)\n'
      'كابل الألواح ($pvDist م $pvMetalAr): $pvCabMm2 mm²\n'
      'كابل البطاريات ($batDist م $batMetalAr): $batCabMm2 mm²';

    setState(() {
      _calcOutput = {
        'panels': '$panelsCount لوح (${actualPvKw.toStringAsFixed(2)} kWp)',
        'inv': '${invKva.toStringAsFixed(1)} kVA / ${resolvedVolt}V',
        'bat': '${reqBatKwh.toStringAsFixed(2)} kWh (${reqBatAh.round()} Ah)',
        'pvCab': '$pvCabMm2 mm² ($pvMetalAr)',
        'batCab': '$batCabMm2 mm² ($batMetalAr)',
      };
    });
  }

  void _saveStudy() {
    if (_calcOutput == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى حساب المنظومة أولاً قبل حفظ الدراسة.')));
      return;
    }
    SamAppState.instance.addStudy('منزلية', 'دراسة منظومة منزلية', _lastSummary);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم حفظ الدراسة في سجل الدراسات.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF0D3B46),
        foregroundColor: Colors.white,
        title: const Text('🏠 المنظومة المنزلية', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
        onSaveStudy: _saveStudy,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _sectionCard(
            title: '1. إعدادات البطاريات وفولتية النظام والكابلات',
            children: [
              InstantCloseDropdownField(
                label: 'ساعات الذروة الشمسية (PSH)',
                hintText: '-- اختر ساعات الذروة الشمسية (PSH) --',
                value: _psh,
                items: const [
                  DropdownMenuItem(value: '5.0', child: Text('5.0 ساعات ذروة شمسية')),
                  DropdownMenuItem(value: '5.5', child: Text('5.5 ساعات ذروة شمسية')),
                  DropdownMenuItem(value: '5.8', child: Text('5.8 ساعات ذروة شمسية')),
                  DropdownMenuItem(value: '6.0', child: Text('6.0 ساعات ذروة شمسية')),
                  DropdownMenuItem(value: '6.2', child: Text('6.2 ساعات ذروة شمسية')),
                  DropdownMenuItem(value: '6.5', child: Text('6.5 ساعات ذروة شمسية')),
                  DropdownMenuItem(value: '7.0', child: Text('7.0 ساعات ذروة شمسية')),
                ],
                onChanged: (v) => setState(() => _psh = v),
              ),
              const SizedBox(height: 12),
              InstantCloseDropdownField(
                label: 'نوع وحجم البطارية',
                hintText: '-- اختر نوع وحجم البطارية --',
                value: _battery,
                items: const [
                  DropdownMenuItem(value: 'lithium_2.5kwh', child: Text('بطارية ليثيوم 2.5 kWh')),
                  DropdownMenuItem(value: 'lithium_5kwh', child: Text('بطارية ليثيوم 5 kWh')),
                  DropdownMenuItem(value: 'lithium_10kwh', child: Text('بطارية ليثيوم 10 kWh')),
                  DropdownMenuItem(value: 'lithium_15kwh', child: Text('بطارية ليثيوم 15 kWh')),
                  DropdownMenuItem(value: 'tubular_100ah', child: Text('بطارية أنبوبية / جل 100 Ah (12V)')),
                  DropdownMenuItem(value: 'tubular_150ah', child: Text('بطارية أنبوبية / جل 150 Ah (12V)')),
                  DropdownMenuItem(value: 'tubular_200ah', child: Text('بطارية أنبوبية / جل 200 Ah (12V)')),
                  DropdownMenuItem(value: 'tubular_250ah', child: Text('بطارية أنبوبية / جل 250 Ah (12V)')),
                ],
                onChanged: (v) => setState(() => _battery = v),
              ),
              const SizedBox(height: 12),
              InstantCloseDropdownField(
                label: 'فولتية النظام (System V)',
                hintText: '-- اختر فولتية النظام --',
                value: _sysVolt,
                items: const [
                  DropdownMenuItem(value: 'auto', child: Text('تلقائي حسب حجم الإنفرتر (Auto)')),
                  DropdownMenuItem(value: '12', child: Text('12 فولت')),
                  DropdownMenuItem(value: '24', child: Text('24 فولت')),
                  DropdownMenuItem(value: '48', child: Text('48 فولت')),
                ],
                onChanged: (v) => setState(() => _sysVolt = v),
              ),
              const SizedBox(height: 12),
              InstantCloseDropdownField(
                label: 'قدرة اللوح الشمسي الواحد',
                hintText: '-- اختر قدرة اللوح الشمسي --',
                value: _panelW,
                items: const [
                  DropdownMenuItem(value: '330', child: Text('330 واط')),
                  DropdownMenuItem(value: '450', child: Text('450 واط')),
                  DropdownMenuItem(value: '550', child: Text('550 واط')),
                  DropdownMenuItem(value: '585', child: Text('585 واط')),
                  DropdownMenuItem(value: '600', child: Text('600 واط')),
                  DropdownMenuItem(value: '650', child: Text('650 واط')),
                  DropdownMenuItem(value: '700', child: Text('700 واط')),
                ],
                onChanged: (v) => setState(() => _panelW = v),
              ),
              const SizedBox(height: 12),
              const Text('مسافة الألواح للإنفرتر (متر) ونوع الكابل *', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF0D3B46))),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(controller: _pvDistCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('المسافة (متر)')),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InstantCloseDropdownField(
                      label: 'كابل الألواح',
                      hintText: '-- نحاس / ألمنيوم --',
                      value: _pvMetal,
                      items: const [
                        DropdownMenuItem(value: 'copper', child: Text('نحاس (Copper)')),
                        DropdownMenuItem(value: 'aluminum', child: Text('ألمنيوم (Aluminum)')),
                      ],
                      onChanged: (v) => setState(() => _pvMetal = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('مسافة البطاريات للإنفرتر (متر) ونوع الكابل *', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5, color: Color(0xFF0D3B46))),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextField(controller: _batDistCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('المسافة (متر)')),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: InstantCloseDropdownField(
                      label: 'كابل البطاريات',
                      hintText: '-- نحاس / ألمنيوم --',
                      value: _batMetal,
                      items: const [
                        DropdownMenuItem(value: 'copper', child: Text('نحاس (Copper)')),
                        DropdownMenuItem(value: 'aluminum', child: Text('ألمنيوم (Aluminum)')),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('حدد الأجهزة المطلوب إضافتها:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  ElevatedButton.icon(
                    onPressed: _addCustomDevice,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('إضافة جهاز جديد آخر'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: Colors.black),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._presetCatalog.map((preset) {
                final checked = _selectedDevices.any((d) => d.id == preset.id);
                return CheckboxListTile(
                  dense: true,
                  value: checked,
                  activeColor: const Color(0xFF2E8B57),
                  title: Text('${preset.icon} ${preset.name} (${preset.watts.toInt()}W)', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  onChanged: (val) => _togglePreset(preset, val ?? false),
                );
              }),
              const Divider(),
              ..._selectedDevices.asMap().entries.map((entry) {
                final idx = entry.key;
                final dev = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(dev.icon, style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                initialValue: dev.name,
                                decoration: _inputDeco('اسم الجهاز'),
                                onChanged: (val) => _selectedDevices[idx] = HomeDeviceEntry(
                                  id: dev.id, name: val, icon: dev.icon, watts: dev.watts, qty: dev.qty, dayHrs: dev.dayHrs, nightHrs: dev.nightHrs,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => setState(() => _selectedDevices.removeAt(idx)),
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: dev.watts.toString(),
                                keyboardType: TextInputType.number,
                                decoration: _inputDeco('واط'),
                                onChanged: (val) => _selectedDevices[idx] = HomeDeviceEntry(
                                  id: dev.id, name: dev.name, icon: dev.icon, watts: double.tryParse(val) ?? 0, qty: dev.qty, dayHrs: dev.dayHrs, nightHrs: dev.nightHrs,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: TextFormField(
                                initialValue: dev.qty.toString(),
                                keyboardType: TextInputType.number,
                                decoration: _inputDeco('العدد'),
                                onChanged: (val) => _selectedDevices[idx] = HomeDeviceEntry(
                                  id: dev.id, name: dev.name, icon: dev.icon, watts: dev.watts, qty: int.tryParse(val) ?? 1, dayHrs: dev.dayHrs, nightHrs: dev.nightHrs,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: TextFormField(
                                initialValue: dev.dayHrs.toString(),
                                keyboardType: TextInputType.number,
                                decoration: _inputDeco('نهار'),
                                onChanged: (val) => _selectedDevices[idx] = HomeDeviceEntry(
                                  id: dev.id, name: dev.name, icon: dev.icon, watts: dev.watts, qty: dev.qty, dayHrs: double.tryParse(val) ?? 0, nightHrs: dev.nightHrs,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: TextFormField(
                                initialValue: dev.nightHrs.toString(),
                                keyboardType: TextInputType.number,
                                decoration: _inputDeco('ليل'),
                                onChanged: (val) => _selectedDevices[idx] = HomeDeviceEntry(
                                  id: dev.id, name: dev.name, icon: dev.icon, watts: dev.watts, qty: dev.qty, dayHrs: dev.dayHrs, nightHrs: double.tryParse(val) ?? 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: _calculate,
                icon: const Icon(Icons.bolt),
                label: const Text('احسب المنظومة المنزلية', style: TextStyle(fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white),
              ),
              if (_calcOutput != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1FAF5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF2E8B57)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('الألواح: ${_calcOutput!['panels']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('الإنفرتر والفولتية: ${_calcOutput!['inv']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('البطاريات: ${_calcOutput!['bat']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('كابل الألواح: ${_calcOutput!['pvCab']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('كابل البطاريات: ${_calcOutput!['batCab']}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SamStoreScreen(openInvoiceDirectly: true))),
                        icon: const Icon(Icons.storefront),
                        label: const Text('إرسال الدراسة إلى متجر وعرض الفاتورة بالتكلفة', style: TextStyle(fontWeight: FontWeight.w800)),
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: Colors.black),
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
  final _distCtrl = TextEditingController(), _hpCtrl = TextEditingController(), _hrsCtrl = TextEditingController();
  String _res = '';

  void _calc() {
    final dist = double.tryParse(_distCtrl.text.trim()), hp = double.tryParse(_hpCtrl.text.trim()), hrs = double.tryParse(_hrsCtrl.text.trim());
    if (_phase == null || _psh == null || _panelW == null || _metal == null || dist == null || hp == null || hrs == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى تعبئة جميع الحقول الإجبارية.')));
      return;
    }
    final kw = hp * 0.746, kwhDay = kw * hrs;
    final panels = (((kwhDay / double.parse(_psh!)) * 1.22 * 1000) / double.parse(_panelW!)).ceil();
    final invKva = (kw * 1.4).ceil();
    final diesel = (kwhDay * 0.30 * 26).round();
    setState(() => _res = 'الإنفرتر الصناعي: $invKva kVA | الألواح: $panels لوح | توفير الديزل الشهري: $diesel لتر');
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
                label: 'نظام التغذية', hintText: '-- اختر النظام --', value: _phase,
                items: const [
                  DropdownMenuItem(value: '3', child: Text('ثلاثي الطور (3-Phase 380V)')),
                  DropdownMenuItem(value: '1', child: Text('أحادي الطور (1-Phase 220V)')),
                ],
                onChanged: (v) => setState(() => _phase = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'ساعات الذروة (PSH)', hintText: '-- اختر ساعات الذروة --', value: _psh,
                items: const [
                  DropdownMenuItem(value: '5.5', child: Text('5.5 ساعة')),
                  DropdownMenuItem(value: '6.0', child: Text('6.0 ساعة')),
                  DropdownMenuItem(value: '6.2', child: Text('6.2 ساعة')),
                  DropdownMenuItem(value: '6.5', child: Text('6.5 ساعة')),
                ],
                onChanged: (v) => setState(() => _psh = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'قدرة اللوح الشمسي', hintText: '-- اختر قدرة اللوح --', value: _panelW,
                items: const [
                  DropdownMenuItem(value: '550', child: Text('550 واط')),
                  DropdownMenuItem(value: '585', child: Text('585 واط')),
                  DropdownMenuItem(value: '650', child: Text('650 واط')),
                ],
                onChanged: (v) => setState(() => _panelW = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'نوع كابل التغذية', hintText: '-- اختر نوع الكابل --', value: _metal,
                items: const [
                  DropdownMenuItem(value: 'copper', child: Text('نحاس (Copper)')),
                  DropdownMenuItem(value: 'aluminum', child: Text('ألمنيوم (Aluminum)')),
                ],
                onChanged: (v) => setState(() => _metal = v),
              ),
              const SizedBox(height: 10),
              TextField(controller: _distCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('مسافة الكابل (متر) *')),
              const SizedBox(height: 10),
              TextField(controller: _hpCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('إجمالي قدرة المحركات (HP) *')),
              const SizedBox(height: 10),
              TextField(controller: _hrsCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('ساعات التشغيل اليومية *')),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _calc, child: const Text('احسب المنظومة الصناعية')),
              if (_res.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_res, style: const TextStyle(fontWeight: FontWeight.w800))),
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
  final _depthCtrl = TextEditingController(), _tankCtrl = TextEditingController(), _flowMinCtrl = TextEditingController();
  String _res = '';

  void _calcPump() {
    final d = double.tryParse(_depthCtrl.text.trim()), t = double.tryParse(_tankCtrl.text.trim()), f = double.tryParse(_flowMinCtrl.text.trim());
    if (_pipeSize == null || _panelW == null || _metal == null || d == null || t == null || f == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى تعبئة جميع الحقول الإجبارية.')));
      return;
    }
    final flowHr = (f * 60) / 1000.0;
    final friction = ((d + t + 100) * 0.018);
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
    final isLarge = flowHr >= 10 || pumpKw >= 5.5;
    final impellers = ((tdh / (isLarge ? 19.5 : 10.5)).round()).clamp(1, 50);
    final panels = (((pumpKw * 1.35) * 1000) / double.parse(_panelW!)).ceil();
    setState(() => _res = 'الغطاس: ${pumpKw.toStringAsFixed(1)} كيلوواط ($hp HP) | المراوح: $impellers مراوح | TDH: ${tdh.toStringAsFixed(1)} م | الألواح: $panels لوح');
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
              const SizedBox(height: 10),
              TextField(controller: _tankCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('ارتفاع الخزان (متر) *')),
              const SizedBox(height: 10),
              TextField(controller: _flowMinCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('التدفق (لتر / دقيقة) *')),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'حجم خط الضخ', hintText: '-- اختر حجم خط الضخ --', value: _pipeSize,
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
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'قدرة اللوح الشمسي', hintText: '-- اختر قدرة اللوح --', value: _panelW,
                items: const [
                  DropdownMenuItem(value: '550', child: Text('550 واط')),
                  DropdownMenuItem(value: '585', child: Text('585 واط')),
                  DropdownMenuItem(value: '650', child: Text('650 واط')),
                ],
                onChanged: (v) => setState(() => _panelW = v),
              ),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'نوع كابل الغطاس', hintText: '-- اختر نوع الكابل --', value: _metal,
                items: const [
                  DropdownMenuItem(value: 'copper', child: Text('نحاس (Copper)')),
                  DropdownMenuItem(value: 'aluminum', child: Text('ألمنيوم (Aluminum)')),
                ],
                onChanged: (v) => setState(() => _metal = v),
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _calcPump, child: const Text('احسب الغطاس والمنظومة')),
              if (_res.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_res, style: const TextStyle(fontWeight: FontWeight.w800))),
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
  String? _installOpt;
  final _clientCtrl = TextEditingController();
  bool _showInvoice = false;

  @override
  void initState() {
    super.initState();
    _showInvoice = widget.openInvoiceDirectly;
    if (SamAppState.instance.invoiceItems.isEmpty) {
      SamAppState.instance.invoiceItems.addAll([
        InvoiceLineItem(name: 'ألواح شمسية (585W)', qty: 4, unitPrice: 85),
        InvoiceLineItem(name: 'إنفرتر (5 kVA)', qty: 1, unitPrice: 475),
        InvoiceLineItem(name: 'بطارية ليثيوم 5 kWh', qty: 1, unitPrice: 750),
      ]);
    }
  }

  double get _subtotal {
    double s = 0;
    for (final it in SamAppState.instance.invoiceItems) {
      s += it.total;
    }
    return s;
  }

  void _confirmAndShowInvoice() {
    if (_installOpt == null || _clientCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار خيار التركيب وإدخال اسم العميل أو رقم التواصل.')),
      );
      return;
    }
    setState(() {
      SamAppState.instance.lastWithInstall = _installOpt == 'with_install';
      SamAppState.instance.lastClientName = _clientCtrl.text.trim();
      _showInvoice = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sub = _subtotal;
    final fee = SamAppState.instance.lastWithInstall ? (sub * 0.12).roundToDouble() : 0.0;
    final grandTotal = sub + fee;

    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, title: const Text('🏪 متجر سام انرجي والفاتورة')),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
        onSaveStudy: () {
          SamAppState.instance.addStudy('فاتورة متجر', 'فاتورة متجر سام انرجي', 'الإجمالي: \$${grandTotal.toStringAsFixed(2)}');
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✓ تم حفظ الفاتورة في سجل الدراسات.')));
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _sectionCard(
            title: 'إرسال الدراسة وتحديد خيار التركيب',
            children: [
              TextField(controller: _clientCtrl, decoration: _inputDeco('اسم العميل أو رقم التواصل *')),
              const SizedBox(height: 10),
              InstantCloseDropdownField(
                label: 'هل المطلوب مع التركيب أو بدون تركيب؟',
                hintText: '-- اختر خيار التركيب --',
                value: _installOpt,
                items: const [
                  DropdownMenuItem(value: 'with_install', child: Text('🛠️ مع التركيب والتشغيل الكامل (+12%)')),
                  DropdownMenuItem(value: 'without_install', child: Text('📦 بدون تركيب (توريد المعدات فقط)')),
                ],
                onChanged: (v) => setState(() {
                  _installOpt = v;
                  SamAppState.instance.lastWithInstall = v == 'with_install';
                }),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _confirmAndShowInvoice,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF5B014), foregroundColor: Colors.black),
                child: const Text('عرض الفاتورة بالتكلفة الإجمالية', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          if (_showInvoice)
            _sectionCard(
              title: '🧾 فاتورة متجر سام انرجي (Sam Energy)',
              children: [
                ...SamAppState.instance.invoiceItems.map(
                  (it) => ListTile(
                    dense: true,
                    title: Text(it.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('الكمية: ${it.qty} × \$${it.unitPrice.toStringAsFixed(2)}'),
                    trailing: Text('\$${it.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ),
                const Divider(),
                Text('قيمة المعدات: \$${sub.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                if (SamAppState.instance.lastWithInstall)
                  Text('رسوم التركيب والتشغيل (12%): \$${fee.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2E8B57))),
                const SizedBox(height: 6),
                Text('الإجمالي الكلي: \$${grandTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0D3B46))),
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
      appBar: AppBar(automaticallyImplyLeading: false, backgroundColor: const Color(0xFF0D3B46), foregroundColor: Colors.white, title: const Text('📂 سجل الدراسات')),
      bottomNavigationBar: BottomScreenActionsBar(
        onBack: () => Navigator.of(context).pop(),
        onSaveStudy: () {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الدراسات محفوظة في السجل.')));
        },
      ),
      body: list.isEmpty
          ? const Center(child: Text('لا توجد دراسات محفوظة بعد.'))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: list.length,
              itemBuilder: (ctx, i) {
                final rec = list[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(rec.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${rec.type} • ${rec.dateStr}\n${rec.details}'),
                  ),
                );
              },
            ),
    );
  }
}

Widget _sectionCard({required String title, required List<Widget> children}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: const Color(0xFFD2DFE3)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0D3B46))),
        const SizedBox(height: 12),
        ...children,
      ],
    ),
  );
}

InputDecoration _inputDeco(String hint) {
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: const Color(0xFFFAFBFD),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFD2DFE3))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFD2DFE3))),
  );
}
