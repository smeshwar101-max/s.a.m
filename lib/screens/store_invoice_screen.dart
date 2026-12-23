import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/app_preferences_controller.dart';
import '../repositories/sam_calculator_api_repository.dart';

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
  final String id;
  final String name;
  final String subtitle;
  final String iconEmoji;
  final Color tintBg;
  final double multiplier;
  final List<_StoreProduct> products;

  const _StoreInfo({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.iconEmoji,
    required this.tintBg,
    required this.multiplier,
    required this.products,
  });
}

class _CartItem {
  final String storeId;
  final String storeName;
  final _StoreProduct product;
  int qty;

  _CartItem({
    required this.storeId,
    required this.storeName,
    required this.product,
    this.qty = 1,
  });
}

class StoreInvoiceScreen extends StatefulWidget {
  final String defaultSummary;
  final double defaultBaseUsd;
  final String? linkedStudyId;
  final SamCalculatorApiRepository? apiRepository;

  const StoreInvoiceScreen({
    super.key,
    required this.defaultSummary,
    required this.defaultBaseUsd,
    this.linkedStudyId,
    this.apiRepository,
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

  late final SamCalculatorApiRepository _api;
  List<_StoreInfo> _stores = [];
  _StoreInfo? _selectedStore;
  bool _loadingStores = true;
  String? _storesError;
  bool _sendingOrder = false;

  bool _withInstall = true;
  bool _withGrounding = true;

  String _trackedAccountKey = samPrefs.currentAccountKey;
  int _trackedSessionRevision = samPrefs.sessionRevision;

  final List<_CartItem> _cart = [];
  final TextEditingController _phoneCtrl = TextEditingController();
  late final TextEditingController _rateCtrl;

  @override
  void initState() {
    super.initState();
    _api = widget.apiRepository ?? samPrefs.samApiRepository;
    _rateCtrl = TextEditingController(
      text: samPrefs.exchangeRateYer.toStringAsFixed(0),
    );
    samPrefs.addListener(_onPrefsChanged);
    _loadStoresFromServer();
  }

  void _onPrefsChanged() {
    if (!mounted) return;
    if (_trackedAccountKey != samPrefs.currentAccountKey ||
        _trackedSessionRevision != samPrefs.sessionRevision) {
      _trackedAccountKey = samPrefs.currentAccountKey;
      _trackedSessionRevision = samPrefs.sessionRevision;
      _cart.clear();
      _phoneCtrl.clear();
      _rateCtrl.text = samPrefs.exchangeRateYer.toStringAsFixed(0);
      _loadStoresFromServer(seedDefaultStudyItem: false);
    }
  }

  Future<void> _loadStoresFromServer({bool seedDefaultStudyItem = true}) async {
    setState(() {
      _loadingStores = true;
      _storesError = null;
    });

    try {
      final rawStores = await _api.fetchActiveStores();
      final mapped = rawStores.map((s) {
        final id = (s['id'] ?? '').toString();
        final name = (s['name'] ?? s['store_name'] ?? 'متجر').toString();
        final subtitle = (s['subtitle'] ?? s['city'] ?? 'متجر معتمد').toString();
        final mult = double.tryParse((s['multiplier'] ?? '1.0').toString()) ?? 1.0;
        return _StoreInfo(
          id: id,
          name: name,
          subtitle: subtitle,
          iconEmoji: '☀️',
          tintBg: const Color(0xFFEAF7F0),
          multiplier: mult,
          products: _defaultProducts,
        );
      }).toList();

      if (!mounted) return;
      setState(() {
        _stores = mapped;
        _selectedStore = mapped.isNotEmpty ? mapped.first : null;
        _loadingStores = false;
      });

      if (seedDefaultStudyItem &&
          widget.defaultBaseUsd > 0 &&
          _selectedStore != null &&
          _cart.isEmpty) {
        _cart.add(
          _CartItem(
            storeId: _selectedStore!.id,
            storeName: _selectedStore!.name,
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
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stores = [];
        _selectedStore = null;
        _storesError = 'تعذر جلب المتاجر من الخادم: $e';
        _loadingStores = false;
      });
    }
  }

  @override
  void dispose() {
    samPrefs.removeListener(_onPrefsChanged);
    _phoneCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  double get _rateYer =>
      max(1.0, double.tryParse(_rateCtrl.text) ?? samPrefs.exchangeRateYer);

  int get _cartCount => _cart.fold(0, (sum, item) => sum + item.qty);

  double get _cartBaseUsd => _cart.fold(0.0, (sum, item) {
        final store = _stores.firstWhere(
          (s) => s.id == item.storeId || s.name == item.storeName,
          orElse: () =>
              _selectedStore ??
              const _StoreInfo(
                id: '',
                name: '',
                subtitle: '',
                iconEmoji: '☀️',
                tintBg: Color(0xFFEAF7F0),
                multiplier: 1.0,
                products: [],
              ),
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

  String _buildInvoiceText() {
    final storeName = _selectedStore?.name ?? 'غير محدد';
    final phone = _phoneCtrl.text.trim();
    return [
      'طلب فاتورة منظومة شمسية - $storeName',
      'الحساب: ${samPrefs.greetingName}',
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

  Future<void> _submitOrderToServer(BuildContext sheetContext) async {
    final store = _selectedStore;
    if (store == null) return;

    setState(() => _sendingOrder = true);
    final orderId = 'ord_${DateTime.now().millisecondsSinceEpoch}';
    final requester = _phoneCtrl.text.trim().isNotEmpty
        ? _phoneCtrl.text.trim()
        : (samPrefs.sessionEmail.isNotEmpty
            ? samPrefs.sessionEmail
            : samPrefs.greetingName);

    try {
      await _api.sendOrder(
        id: orderId,
        storeId: store.id,
        storeName: store.name,
        requesterName: requester,
        totalAmount: _totalUsd,
        linkedStudyId: widget.linkedStudyId,
      );
      await Clipboard.setData(ClipboardData(text: _buildInvoiceText()));
      if (!sheetContext.mounted) return;
      Navigator.pop(sheetContext);
      if (!mounted) return;
      setState(() => _cart.clear());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إرسال الفاتورة إلى ${store.name}')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر إرسال الفاتورة: $e')),
      );
    } finally {
      if (mounted) setState(() => _sendingOrder = false);
    }
  }

  void _openCartSheet() {
    if (_selectedStore == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('لا يوجد متجر نشط لإرسال الفاتورة.')),
      );
      return;
    }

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
                      'المتجر المعتمد: ${_selectedStore!.name}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: _solarGreen,
                      ),
                    ),
                    const Divider(height: 18),
                    if (_cart.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('السلة فارغة حالياً.'),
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
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () {
                              setState(() => _cart.remove(item));
                              setSheetState(() {});
                            },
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
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: _solarGreen,
                            ),
                            onPressed: _sendingOrder
                                ? null
                                : () => _submitOrderToServer(ctx),
                            icon: const Icon(Icons.send_rounded),
                            label: Text(
                              _sendingOrder ? 'جاري الإرسال...' : 'إرسال الفاتورة',
                            ),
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
          title: const Text('متاجر المنظومات والفاتورة'),
          actions: [
            IconButton(
              onPressed: () => _loadStoresFromServer(seedDefaultStudyItem: false),
              icon: const Icon(Icons.refresh),
              tooltip: 'تحديث المتاجر',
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
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المتاجر المعتمدة (${_stores.length})',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_loadingStores)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_storesError != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                        _storesError!,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    )
                  else if (_stores.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'لا توجد متاجر نشطة حالياً في الإدارة.',
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    )
                  else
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
                        final isSelected = _selectedStore?.id == store.id &&
                            _selectedStore?.name == store.name;
                        return InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => setState(() => _selectedStore = store),
                          child: Container(
                            padding: const EdgeInsets.all(12),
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
                                Text(
                                  store.iconEmoji,
                                  style: const TextStyle(fontSize: 28),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  store.name,
                                  textAlign: TextAlign.center,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? _darkTeal : titleColor,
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
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: _solarGreen),
              onPressed: _stores.isEmpty ? null : _openCartSheet,
              icon: const Icon(Icons.shopping_cart_checkout),
              label: Text('عرض السلة والفاتورة ($_cartCount)'),
            ),
          ],
        ),
      ),
    );
  }
}

