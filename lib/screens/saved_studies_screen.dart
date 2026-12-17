import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_preferences_controller.dart';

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
                              subtitle: Text('\u200F${r.summary.replaceAll(' | ', '\n\u200F')}\n\u200Fالوقت: ${r.createdAt}', textDirection: TextDirection.rtl, textAlign: TextAlign.right),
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
