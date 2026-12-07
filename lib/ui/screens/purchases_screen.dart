import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../services/report_service.dart';
import '../../state/providers.dart';
import '../forms/purchase_form.dart';
import '../widgets/movement_tile.dart';
import '../widgets/widgets.dart';

/// الوارد: كل المشتريات من الموردين
class PurchasesScreen extends ConsumerStatefulWidget {
  const PurchasesScreen({super.key});

  @override
  ConsumerState<PurchasesScreen> createState() => _PurchasesScreenState();
}

class _PurchasesScreenState extends ConsumerState<PurchasesScreen> {
  Period _period = Period.month;

  @override
  Widget build(BuildContext context) {
    final r = Report.build(
      period: _period,
      products: ref.watch(productsProvider),
      allSales: ref.watch(salesProvider),
      allPurchases: ref.watch(purchasesProvider),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('المشتريات (الوارد)')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PurchaseForm())),
        icon: const Icon(Icons.add),
        label: const Text('شراء جديد'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          ChoiceRow<Period>(values: Period.values, selected: _period, label: (p) => p.label, onChanged: (p) => setState(() => _period = p)),
          const SizedBox(height: 14),
          StatTile(label: 'إجمالي المشتريات', value: money(r.totalPurchases), icon: Icons.local_shipping_outlined, color: AppColors.goldLight),
          const SizedBox(height: 12),
          for (final l in r.byProduct.values)
            if (l.boughtUnits > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: LuxCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(children: [
                    Expanded(child: Text('${l.product.name}: ${l.product.breakdown(l.boughtUnits)}', style: const TextStyle(fontWeight: FontWeight.w700))),
                    Text(money(l.purchases), style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
                  ]),
                ),
              ),
          SectionTitle('العمليات (${r.purchases.length})'),
          if (r.purchases.isEmpty)
            const EmptyState(icon: Icons.local_shipping_outlined, text: 'مفيش مشتريات في الفترة دي')
          else
            for (final p in r.purchases) MovementTile(movement: p),
        ],
      ),
    );
  }
}
