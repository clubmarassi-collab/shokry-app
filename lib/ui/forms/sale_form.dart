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

/// تسجيل بيع لتاجر — بالكرتونة أو بالعلبة أو بالقطعة
class SaleForm extends ConsumerStatefulWidget {
  const SaleForm({super.key});

  @override
  ConsumerState<SaleForm> createState() => _SaleFormState();
}

class _SaleFormState extends ConsumerState<SaleForm> {
  String? _traderId;
  String? _productId;
  UnitType _unit = UnitType.carton;
  PayMethod _method = PayMethod.cash;
  final _qty = TextEditingController(text: '1');
  final _price = TextEditingController();
  final _note = TextEditingController();
  final DateTime _date = DateTime.now(); // التاريخ والوقت أوتوماتيك

  Product? get _product => _productId == null ? null : ref.read(productsProvider.notifier).byId(_productId!);
  double get _q => double.tryParse(_qty.text) ?? 0;
  double get _p => double.tryParse(_price.text) ?? 0;
  double get _total => _q * _p;
  int get _units => _product == null ? 0 : (_q * _product!.factor(_unit)).round();

  @override
  void initState() {
    super.initState();
    final products = ref.read(productsProvider);
    if (products.isNotEmpty) {
      _productId = products.first.id;
      _fillPrice();
    }
  }

  void _fillPrice() {
    final p = _product;
    if (p == null) return;
    final d = p.defaultPrice(_unit);
    _price.text = d > 0 ? d.toStringAsFixed(d % 1 == 0 ? 0 : 2) : '';
  }

  Future<void> _addTrader() async {
    final r = await showContactDialog(context, title: 'تاجر جديد');
    if (r == null) return;
    final t = Trader(id: newId(), name: r.name, phone: r.phone, notes: r.notes);
    await ref.read(tradersProvider.notifier).save(t);
    setState(() => _traderId = t.id);
  }

  Future<void> _save() async {
    final p = _product;
    if (_traderId == null || p == null || _q <= 0 || _p <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اختار التاجر والصنف واكتب الكمية والسعر')));
      return;
    }
    final stock = ref.read(stockProvider)[p.id];
    if (stock != null && _units > stock.balance) {
      final go = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('المخزن مش مكفّي'),
          content: Text('المتاح: ${p.breakdown(stock.balance)}\nالمطلوب: ${p.breakdown(_units)}\n\nتكمّل برضه؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('رجوع')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('كمّل')),
          ],
        ),
      );
      if (go != true) return;
    }
    final avg = stock?.avgUnitCost ?? p.unitCost;
    final sale = Sale(
      id: newId(),
      traderId: _traderId!,
      productId: p.id,
      unit: _unit,
      qty: _q,
      unitPrice: _p,
      total: _total,
      cost: _units * avg,
      method: _method,
      date: _date,
      units: _units,
      note: _note.text.trim(),
    );
    await ref.read(salesProvider.notifier).save(sale);
    if (!mounted) return;
    final trader = ref.read(tradersProvider.notifier).byId(sale.traderId);
    await showDialog(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('✅ اتسجّل البيع'),
        content: Text('الإجمالي ${money(sale.total)}\nالربح ${money(sale.profit)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('تمام')),
          FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            icon: const Icon(Icons.send, size: 18),
            label: const Text('ابعت للتاجر واتساب'),
            onPressed: () {
              WhatsAppService.send(WhatsAppService.saleText(sale, p, trader), phone: trader?.phone ?? '');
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
    final traders = ref.watch(tradersProvider);
    final products = ref.watch(productsProvider);
    final stock = ref.watch(stockProvider);
    final p = _product;

    return Scaffold(
      appBar: AppBar(title: const Text('بيع جديد')),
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
          const SectionTitle('التاجر'),
          Row(children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _traderId,
                isExpanded: true,
                hint: const Text('اختار التاجر'),
                items: [for (final t in traders) DropdownMenuItem(value: t.id, child: Text(t.name))],
                onChanged: (v) => setState(() => _traderId = v),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(onPressed: _addTrader, icon: const Icon(Icons.person_add_alt_1), tooltip: 'تاجر جديد'),
          ]),
          const SectionTitle('الصنف'),
          ChoiceRow<String>(
            values: [for (final x in products) x.id],
            selected: _productId ?? '',
            label: (id) => products.firstWhere((x) => x.id == id).name,
            onChanged: (v) => setState(() {
              _productId = v;
              _fillPrice();
            }),
          ),
          if (p != null && stock[p.id] != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('المتاح في المخزن: ${p.breakdown(stock[p.id]!.balance)}', style: const TextStyle(color: AppColors.muted)),
            ),
          const SectionTitle('بيع بـ'),
          if (p != null)
            ChoiceRow<UnitType>(
              values: UnitType.values,
              selected: _unit,
              label: (u) => '${p.unitLabel(u)} (${p.factor(u)} ${p.unitName})',
              onChanged: (u) => setState(() {
                _unit = u;
                _fillPrice();
              }),
            ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _qty,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'الكمية (${p?.unitLabel(_unit) ?? ''})'),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'سعر ال${p?.unitLabel(_unit) ?? ''}'),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ]),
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
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _row('الكمية بالقطعة', p == null ? '-' : '${_units} ${p.unitName} (${p.breakdown(_units)})'),
              _row('الإجمالي', money(_total), big: true),
              if (p != null) _row('الربح المتوقع', money(_total - _units * (stock[p.id]?.avgUnitCost ?? p.unitCost)), color: AppColors.ok),
            ]),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: const Text('حفظ البيع')),
        ],
      ),
    );
  }

  Widget _row(String a, String b, {bool big = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Text(a, style: const TextStyle(color: AppColors.muted))),
          Text(b, style: TextStyle(fontWeight: FontWeight.w800, fontSize: big ? 20 : 15, color: color ?? (big ? AppColors.gold : AppColors.text))),
        ]),
      );
}
