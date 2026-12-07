import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/constants.dart';
import '../../core/format.dart';
import '../../data/models/models.dart';
import '../../services/whatsapp_service.dart';
import '../../state/providers.dart';
import '../widgets/widgets.dart';
import 'contact_dialog.dart';

/// تسجيل وارد: شراء بضاعة من مورد
class PurchaseForm extends ConsumerStatefulWidget {
  const PurchaseForm({super.key});

  @override
  ConsumerState<PurchaseForm> createState() => _PurchaseFormState();
}

class _PurchaseFormState extends ConsumerState<PurchaseForm> {
  String? _supplierId;
  String? _productId;
  UnitType _unit = UnitType.carton;
  PayMethod _method = PayMethod.cash;
  final _qty = TextEditingController(text: '1');
  final _total = TextEditingController();
  final _note = TextEditingController();
  final DateTime _date = DateTime.now();

  Product? get _product => _productId == null ? null : ref.read(productsProvider.notifier).byId(_productId!);
  double get _q => double.tryParse(_qty.text) ?? 0;
  double get _t => double.tryParse(_total.text) ?? 0;
  int get _units => _product == null ? 0 : (_q * _product!.factor(_unit)).round();

  @override
  void initState() {
    super.initState();
    final products = ref.read(productsProvider);
    if (products.isNotEmpty) {
      _productId = products.first.id;
      _fillTotal();
    }
  }

  /// الإجمالي الافتراضي = عدد القطع × تكلفة القطعة (من سعر الكرتونة)
  void _fillTotal() {
    final p = _product;
    if (p == null) return;
    final v = _units * p.unitCost;
    _total.text = v.toStringAsFixed(v % 1 == 0 ? 0 : 2);
  }

  Future<void> _addSupplier() async {
    final r = await showContactDialog(context, title: 'مورد جديد');
    if (r == null) return;
    final s = Supplier(id: newId(), name: r.name, phone: r.phone, notes: r.notes);
    await ref.read(suppliersProvider.notifier).save(s);
    setState(() => _supplierId = s.id);
  }

  Future<void> _save() async {
    final p = _product;
    if (_supplierId == null || p == null || _q <= 0 || _t <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختار المورد والصنف واكتب الكمية والمبلغ')));
      return;
    }
    final x = Purchase(
      id: newId(),
      supplierId: _supplierId!,
      productId: p.id,
      unit: _unit,
      qty: _q,
      total: _t,
      method: _method,
      date: _date,
      units: _units,
      note: _note.text.trim(),
    );
    await ref.read(purchasesProvider.notifier).save(x);
    if (!mounted) return;
    final s = ref.read(suppliersProvider.notifier).byId(x.supplierId);
    await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('✅ البضاعة دخلت المخزن'),
        content: Text('${p.breakdown(x.units)}\nبإجمالي ${money(x.total)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('تمام')),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.send, size: 18),
            label: const Text('ابعت للمورد واتساب'),
            onPressed: () {
              WhatsAppService.send(WhatsAppService.purchaseText(x, p, s), phone: s?.phone ?? '');
              Navigator.pop(c);
            },
          ),
        ],
      ),
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final suppliers = ref.watch(suppliersProvider);
    final products = ref.watch(productsProvider);
    final p = _product;

    return Scaffold(
      appBar: AppBar(title: const Text('شراء جديد (وارد)')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          LuxCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              const Icon(Icons.schedule, color: AppColors.gold, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(dateTime(_date), style: const TextStyle(color: AppColors.muted))),
            ]),
          ),
          const SectionTitle('المورد'),
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _supplierId,
                isExpanded: true,
                hint: const Text('اختار المورد'),
                items: [for (final s in suppliers) DropdownMenuItem(value: s.id, child: Text(s.name))],
                onChanged: (v) => setState(() => _supplierId = v),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: _addSupplier, icon: const Icon(Icons.add_business), tooltip: 'مورد جديد'),
          ]),
          const SectionTitle('الصنف'),
          ChoiceRow<String>(
            values: [for (final x in products) x.id],
            selected: _productId ?? '',
            label: (id) => products.firstWhere((x) => x.id == id).name,
            onChanged: (v) => setState(() {
              _productId = v;
              _fillTotal();
            }),
          ),
          const SectionTitle('الكمية بـ'),
          if (p != null)
            ChoiceRow<UnitType>(
              values: UnitType.values,
              selected: _unit,
              label: (u) => p.unitLabel(u),
              onChanged: (u) => setState(() {
                _unit = u;
                _fillTotal();
              }),
            ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _qty,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'الكمية (${p?.unitLabel(_unit) ?? ''})'),
                onChanged: (_) => setState(_fillTotal),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _total,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'إجمالي التكلفة'),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ]),
          if (p != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('تكلفة الكرتونة الافتراضية ${money(p.cartonCost)} · ${p.unitsPerCarton} ${p.unitName} · ${p.boxesPerCarton} ${p.boxName}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
            ),
          const SectionTitle('طريقة الدفع'),
          ChoiceRow<PayMethod>(
            values: PayMethod.values,
            selected: _method,
            label: (m) => m.label,
            onChanged: (m) => setState(() => _method = m),
          ),
          const SizedBox(height: 14),
          TextField(controller: _note, decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)')),
          const SizedBox(height: 18),
          LuxCard(
            highlight: true,
            child: Row(children: [
              Expanded(child: Text(p == null ? '' : 'هيدخل المخزن: ${p.breakdown(_units)}')),
              Text(money(_t), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.gold)),
            ]),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: const Text('حفظ الشراء')),
        ],
      ),
    );
  }
}
