import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_preferences_controller.dart';

class _StoreProduct {
  final String id;
  final String name;
  final String category;
  final String spec;
  final double baseUsd;

  const _StoreProduct({
    required this.id,
    required this.name,
    required this.category,
    required this.spec,
    required this.baseUsd,
  });
}

class _StoreInfo {
  final String name;
  final String subtitle;
  final String iconEmoji;
  final Color tintBg;
  final double multiplier;
  final List<_StoreProduct> products;

  const _StoreInfo({
    required this.name,
    required this.subtitle,
    required this.iconEmoji,
    required this.tintBg,
    required this.multiplier,
    required this.products,
  });
}

class _CartItem {
  final String storeName;
  final _StoreProduct product;
  int qty;

  _CartItem({
    required this.storeName,
    required this.product,
    this.qty = 1,
  });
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
  static const Color _darkTeal = Color(0xFF0E4D54);
  static const Color _solarGreen = Color(0xFF2E8B57);
  static const Color _softBg = Color(0xFFF1F4F5);

  static const List<_StoreProduct> _defaultProducts = [
    _StoreProduct(
      id: 'p1',
      name: 'لوح شمسي 585W TOPCon',
      category: 'الألواح',
      spec: 'كفاءة عالية - تارينا / جينكو',
      baseUsd: 135,
    ),
    _StoreProduct(
      id: 'p2',
      name: 'بطارية ليثيوم 51.2V 100Ah',
      category: 'البطاريات',
      spec: 'LiFePO4 - 6000 دورة',
      baseUsd: 1180,
    ),
    _StoreProduct(
      id: 'p3',
      name: 'إنفرتر هجين 6kW',
      category: 'الإنفرترات',
      spec: 'موجة جيبية نقية - MPPT مزدوج',
      baseUsd: 690,
    ),
    _StoreProduct(
      id: 'p4',
      name: 'كابل شمسي DC 6mm²',
      category: 'الكابلات',
      spec: 'نحاس نقي - مقاومة للأشعة',
      baseUsd: 145,
    ),
  ];

  static final List<_StoreInfo> _stores = [
    _StoreInfo(
      name: 'متجر سام انرجي (Sam Energy)',
      subtitle: 'الأسعار المرجعية المعتمدة',
      iconEmoji: '☀️',
      tintBg: Color(0xFFEAF7F0),
      multiplier: 1.00,
      products: [
        ..._defaultProducts,
        _StoreProduct(
          id: 'sam_pkg',
          name: 'بكج منظومة منزلية 3kW',
          category: 'باقات',
          spec: 'ألواح + إنفرتر + بطاريات',
          baseUsd: 1650,
        ),
      ],
    ),
    _StoreInfo(
      name: 'متجر البكري للطاقة الشمسية',
      subtitle: 'توريد ألواح وبطاريات',
      iconEmoji: '🔆',
      tintBg: Color(0xFFFFF8E6),
      multiplier: 1.03,
      products: _defaultProducts,
    ),
    _StoreInfo(
      name: 'متجر الحجاجي للطاقة الشمسية',
      subtitle: 'عروض الإنفرترات والمضخات',
      iconEmoji: '⚡',
      tintBg: Color(0xFFEBF5FF),
      multiplier: 0.98,
      products: _defaultProducts,
    ),
    _StoreInfo(
      name: 'متجر المقبلي للطاقة الشمسية',
      subtitle: 'حلول بطاريات الليثيوم والجيل',
      iconEmoji: '🔋',
      tintBg: Color(0xFFE8F6EF),
      multiplier: 1.02,
      products: _defaultProducts,
    ),
    _StoreInfo(
      name: 'الراعبي للطاقة الشمسية (Al-Raebi For Solar Energy)',
      subtitle: 'منظومات متكاملة وتركيب',
      iconEmoji: '🌞',
      tintBg: Color(0xFFFFF3E0),
      multiplier: 1.04,
      products: _defaultProducts,
    ),
    _StoreInfo(
      name: 'ملك الطاقة - حمود جرمان وأخوانة (GEN GARMAN)',
      subtitle: 'تجهيزات الطاقة والإنفرترات',
      iconEmoji: '👑',
      tintBg: Color(0xFFF3E8FF),
      multiplier: 1.01,
      products: _defaultProducts,
    ),
    _StoreInfo(
      name: 'مؤسسة الحمزي التجارية',
      subtitle: 'كابلات ومستلزمات التمديد',
      iconEmoji: '🏬',
      tintBg: Color(0xFFE0F2FE),
      multiplier: 0.99,
      products: _defaultProducts,
    ),
    _StoreInfo(
      name: 'أكتس لأنظمة الطاقة وحلولها (ACTES)',
      subtitle: 'أنظمة صناعية وتجارية',
      iconEmoji: '🛠️',
      tintBg: Color(0xFFF1F5F9),
      multiplier: 1.05,
      products: _defaultProducts,
    ),
  ];

  _StoreInfo _selectedStore = _stores.first;
  bool _withInstall = true;
  bool _withGrounding = true;

  final List<_CartItem> _cart = [];
  final TextEditingController _phoneCtrl = TextEditingController();
  late final TextEditingController _rateCtrl;

  @override
  void initState() {
    super.initState();
    _rateCtrl = TextEditingController(
      text: samPrefs.exchangeRateYer.toStringAsFixed(0),
    );
    if (widget.defaultBaseUsd > 0) {
      _cart.add(
        _CartItem(
          storeName: _selectedStore.name,
          product: _StoreProduct(
            id: 'study_base',
            name: widget.defaultSummary.isNotEmpty
                ? widget.defaultSummary
                : 'دراسة منظومة شمسية',
            category: 'دراسة',
            spec: 'من الحاسبة',
            baseUsd: widget.defaultBaseUsd,
          ),
          qty: 1,
        ),
      );
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  double get _rateYer =>
      max(1.0, double.tryParse(_rateCtrl.text) ?? samPrefs.exchangeRateYer);

  int get _cartCount => _cart.fold(0, (sum, item) => sum + item.qty);

  double get _cartBaseUsd => _cart.fold(0.0, (sum, item) {
        final store = _stores.firstWhere(
          (s) => s.name == item.storeName,
          orElse: () => _selectedStore,
        );
        return sum + (item.product.baseUsd * store.multiplier * item.qty);
      });

  double get _subUsd {
    final groundingUsd = _withGrounding ? samPrefs.groundingUsd : 0.0;
    return _cartBaseUsd + groundingUsd;
  }

  double get _installUsd =>
      _withInstall ? (_subUsd * (samPrefs.installRatePct / 100.0)) : 0.0;

  double get _totalUsd => _subUsd + _installUsd;

  void _addProductToCart(_StoreProduct product) {
    final idx = _cart.indexWhere(
      (c) => c.storeName == _selectedStore.name && c.product.id == product.id,
    );
    setState(() {
      if (idx >= 0) {
        _cart[idx].qty += 1;
      } else {
        _cart.add(_CartItem(storeName: _selectedStore.name, product: product));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تمت إضافة "${product.name}" إلى السلة'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _openStoreProductsSheet(_StoreInfo store) {
    setState(() => _selectedStore = store);
    final categories = <String>{
      'الكل',
      ...store.products.map((p) => p.category),
    }.toList();
    String selectedCategory = 'الكل';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filteredProducts = selectedCategory == 'الكل'
              ? store.products
              : store.products
                  .where((p) => p.category == selectedCategory)
                  .toList();

          return Directionality(
            textDirection: TextDirection.rtl,
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.76,
              minChildSize: 0.48,
              maxChildSize: 0.94,
              builder: (_, controller) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: store.tintBg,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            store.iconEmoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                store.name,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.bold,
                                  color: _darkTeal,
                                ),
                              ),
                              Text(
                                store.subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF4B5563),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final cat = categories[idx];
                          final isSelected = cat == selectedCategory;
                          return ChoiceChip(
                            label: Text(
                              cat,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected ? Colors.white : _darkTeal,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: _darkTeal,
                            backgroundColor: const Color(0xFFEAF2F3),
                            showCheckmark: false,
                            side: BorderSide(
                              color: isSelected
                                  ? _darkTeal
                                  : const Color(0xFFCBD5E1),
                            ),
                            onSelected: (_) {
                              setSheetState(() {
                                selectedCategory = cat;
                              });
                            },
                          );
                        },
                      ),
                    ),
                    const Divider(height: 20),
                    Expanded(
                      child: filteredProducts.isEmpty
                          ? const Center(
                              child: Text(
                                'لا توجد منتجات في هذا القسم حالياً',
                                style: TextStyle(
                                  color: Color(0xFF6B7280),
                                  fontSize: 14,
                                ),
                              ),
                            )
                          : ListView.separated(
                              controller: controller,
                              itemCount: filteredProducts.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) {
                                final product = filteredProducts[i];
                                final priceUsd =
                                    product.baseUsd * store.multiplier;
                                return Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              product.name,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Color(0xFF111827),
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              '${product.category} • ${product.spec}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF4B5563),
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              '\$${priceUsd.toStringAsFixed(0)} • ${formatYer(priceUsd * _rateYer, lang: samPrefs.lang)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: _solarGreen,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor: _darkTeal,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                        ),
                                        onPressed: () {
                                          _addProductToCart(product);
                                          setSheetState(() {});
                                        },
                                        child: const Text('إضافة'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: _solarGreen,
                        ),
                        onPressed: () {
                          Navigator.pop(ctx);
                          _openCartSheet();
                        },
                        icon: const Icon(Icons.shopping_cart_checkout),
                        label: Text('عرض السلة والفاتورة ($_cartCount)'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _buildInvoiceText() {
    final phone = _phoneCtrl.text.trim();
    return [
      'طلب فاتورة منظومة شمسية - ${_selectedStore.name}',
      if (phone.isNotEmpty) 'رقم تواصل العميل: $phone',
      if (widget.defaultSummary.isNotEmpty)
        'تفاصيل الدراسة: ${widget.defaultSummary}',
      if (_cart.isNotEmpty)
        'المنتجات: ${_cart.map((e) => "${e.product.name} (${e.storeName}) ×${e.qty}").join("، ")}',
      'سعر الصرف: ${_rateYer.toStringAsFixed(0)} ر.ي / \$',
      'التكلفة الأساسية: \$${_subUsd.toStringAsFixed(2)} (${formatYer(_subUsd * _rateYer, lang: samPrefs.lang)})',
      'التركيب: \$${_installUsd.toStringAsFixed(2)} (${formatYer(_installUsd * _rateYer, lang: samPrefs.lang)})',
      'الإجمالي التقديري: \$${_totalUsd.toStringAsFixed(2)} (${formatYer(_totalUsd * _rateYer, lang: samPrefs.lang)})',
    ].join('\n');
  }

  void _openCartSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final invoiceText = _buildInvoiceText();
          return Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                16,
                16,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'سلة المشتريات والفاتورة',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: _darkTeal,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    Text(
                      'المتجر المعتمد: ${_selectedStore.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _solarGreen,
                      ),
                    ),
                    const Divider(height: 18),
                    if (_cart.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'السلة فارغة حالياً. اضغط على أي متجر لاختيار المنتجات.',
                        ),
                      )
                    else
                      ..._cart.map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            item.product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('${item.storeName} • ×${item.qty}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () {
                                  setState(() {
                                    if (item.qty > 1) {
                                      item.qty -= 1;
                                    } else {
                                      _cart.remove(item);
                                    }
                                  });
                                  setSheetState(() {});
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () {
                                  setState(() => _cart.remove(item));
                                  setSheetState(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _rateCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) {
                        setState(() {});
                        setSheetState(() {});
                      },
                      decoration: const InputDecoration(
                        labelText: 'سعر الصرف (ريال يمني / دولار)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      maxLength: 9,
                      decoration: const InputDecoration(
                        labelText: 'رقم هاتف التواصل (9 أرقام)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'شامل التركيب والتشغيل (+${samPrefs.installRatePct.toStringAsFixed(0)}%)',
                      ),
                      value: _withInstall,
                      onChanged: (v) {
                        setState(() => _withInstall = v);
                        setSheetState(() {});
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('شامل منظومة التأريض (الصواعق)'),
                      value: _withGrounding,
                      onChanged: (v) {
                        setState(() => _withGrounding = v);
                        setSheetState(() {});
                      },
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF7F0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الإجمالي: \$${_totalUsd.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _darkTeal,
                            ),
                          ),
                          Text(
                            formatYer(_totalUsd * _rateYer, lang: samPrefs.lang),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _solarGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: _solarGreen,
                            ),
                            onPressed: () async {
                              await Clipboard.setData(
                                ClipboardData(text: invoiceText),
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'تم نسخ وتجهيز الفاتورة لـ ${_selectedStore.name}',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.send_rounded),
                            label: const Text('إرسال الفاتورة'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(
                              ClipboardData(text: invoiceText),
                            );
                            if (!ctx.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم نسخ نص الفاتورة')),
                            );
                          },
                          icon: const Icon(Icons.copy_all),
                          label: const Text('نسخ'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0B161B) : _softBg;
    final cardBg = isDark ? const Color(0xFF132229) : Colors.white;
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: _darkTeal,
          foregroundColor: Colors.white,
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'متاجر المنظومات والفاتورة',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                'SAM Calc',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 8, bottom: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(2),
                  child: Image.asset(
                    'assets/images/sam_energy_logo.png',
                    width: 36,
                    height: 36,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'سلة المشتريات: $_cartCount عنصر',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '\$${_totalUsd.toStringAsFixed(2)} • ${formatYer(_totalUsd * _rateYer, lang: samPrefs.lang)}',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _solarGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _openCartSheet,
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: Text(
                        'عرض السلة والفاتورة ($_cartCount)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المتاجر المعتمدة (اضغط على أيقونة المتجر)',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.96,
                    ),
                    itemCount: _stores.length,
                    itemBuilder: (context, index) {
                      final store = _stores[index];
                      final isSelected = store.name == _selectedStore.name;
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _openStoreProductsSheet(store),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFEAF7F0)
                                : cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? _solarGreen
                                  : const Color(0xFFE5E7EB),
                              width: isSelected ? 1.8 : 1.0,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: store.tintBg,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  store.iconEmoji,
                                  style: const TextStyle(fontSize: 28),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                store.name,
                                textAlign: TextAlign.center,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? _darkTeal : titleColor,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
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
