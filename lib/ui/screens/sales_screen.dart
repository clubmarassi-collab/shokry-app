import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../services/report_service.dart';
import '../../state/providers.dart';
import '../forms/sale_form.dart';
import '../widgets/movement_tile.dart';
import '../widgets/widgets.dart';

/// الصادر: كل المبيعات
class SalesScreen extends ConsumerStatefulWidget {
  const SalesScreen({super.key});

  @override
  ConsumerState<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends ConsumerState<SalesScreen> {
  Period _period = Period.today;

  @override
  Widget build(BuildContext context) {
    final r = Report.build(
      period: _period,
      products: ref.watch(productsProvider),
      allSales: ref.watch(salesProvider),
      allPurchases: ref.watch(purchasesProvider),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('المبيعات (الصادر)')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SaleForm())),
        icon: const Icon(Icons.add),
        label: const Text('بيع جديد'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          ChoiceRow<Period>(values: Period.values, selected: _period, label: (p) => p.label, onChanged: (p) => setState(() => _period = p)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: StatTile(label: 'المبيعات', value: money(r.totalSales), icon: Icons.payments_outlined)),
            const SizedBox(width: 12),
            Expanded(child: StatTile(label: 'الربح', value: money(r.totalProfit), icon: Icons.trending_up, color: AppColors.ok)),
          ]),
          SectionTitle('العمليات (${r.sales.length})'),
          if (r.sales.isEmpty)
            const EmptyState(icon: Icons.point_of_sale, text: 'مفيش مبيعات في الفترة دي')
          else
            for (final s in r.sales) MovementTile(movement: s),
        ],
      ),
    );
  }
}
