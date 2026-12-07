import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/models/models.dart';
import '../../state/providers.dart';
import '../widgets/widgets.dart';

/// الأصناف: التكلفة وأسعار البيع الافتراضية
class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('الأصناف والأسعار')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final p in products) ...[
            LuxCard(
              onTap: () => _edit(context, ref, p),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(p.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.gold))),
                  const Icon(Icons.edit, color: AppColors.muted, size: 18),
                ]),
                const SizedBox(height: 6),
                Text('الكرتونة = ${p.unitsPerCarton} ${p.unitName} = ${p.boxesPerCarton} ${p.boxName} (كل ${p.boxName} ${p.unitsPerBox})'),
                Text('تكلفة الكرتونة ${money(p.cartonCost)} · تكلفة ال${p.unitName} ${money(p.unitCost)} · تكلفة ال${p.boxName} ${money(p.unitCost * p.unitsPerBox)}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                const Divider(height: 22),
                _price('سعر بيع الكرتونة', p.priceCarton, p.cartonCost),
                _price('سعر بيع ال${p.boxName}', p.priceBox, p.unitCost * p.unitsPerBox),
                _price('سعر بيع ال${p.unitName}', p.priceUnit, p.unitCost),
              ]),
            ),
            const SizedBox(height: 12),
          ],
          const Text('دوس على الصنف علشان تعدّل التكلفة وأسعار البيع. الأسعار دي بتتكتب لوحدها في شاشة البيع، وتقدر تغيّرها في كل فاتورة.',
              style: TextStyle(color: AppColors.muted, fontSize: 12.5)),
        ],
      ),
    );
  }

  Widget _price(String label, double price, double cost) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(label)),
          Text(price > 0 ? money(price) : 'مش متحدد', style: TextStyle(fontWeight: FontWeight.w700, color: price > 0 ? AppColors.text : AppColors.bad)),
          if (price > 0) ...[
            const SizedBox(width: 8),
            Text('(ربح ${money(price - cost)})', style: const TextStyle(color: AppColors.ok, fontSize: 12)),
          ],
        ]),
      );

  Future<void> _edit(BuildContext context, WidgetRef ref, Product p) async {
    String f(double v) => v == 0 ? '' : v.toStringAsFixed(v % 1 == 0 ? 0 : 2);
    final cost = TextEditingController(text: f(p.cartonCost));
    final pc = TextEditingController(text: f(p.priceCarton));
    final pb = TextEditingController(text: f(p.priceBox));
    final pu = TextEditingController(text: f(p.priceUnit));
    InputDecoration d(String l) => InputDecoration(labelText: l, suffixText: 'ج');
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.navy2,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.of(c).viewInsets.bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(p.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.gold)),
          const SizedBox(height: 14),
          TextField(controller: cost, keyboardType: TextInputType.number, decoration: d('تكلفة الكرتونة من المورد')),
          const SizedBox(height: 10),
          TextField(controller: pc, keyboardType: TextInputType.number, decoration: d('سعر بيع الكرتونة')),
          const SizedBox(height: 10),
          TextField(controller: pb, keyboardType: TextInputType.number, decoration: d('سعر بيع ال${p.boxName}')),
          const SizedBox(height: 10),
          TextField(controller: pu, keyboardType: TextInputType.number, decoration: d('سعر بيع ال${p.unitName}')),
          const SizedBox(height: 18),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
        ]),
      ),
    );
    if (ok != true) return;
    double n(TextEditingController c) => double.tryParse(c.text) ?? 0;
    await ref.read(productsProvider.notifier).save(p.copyWith(
          cartonCost: n(cost) > 0 ? n(cost) : p.cartonCost,
          priceCarton: n(pc),
          priceBox: n(pb),
          priceUnit: n(pu),
        ));
  }
}
