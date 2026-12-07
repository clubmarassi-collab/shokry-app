import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../services/report_service.dart';
import '../../state/providers.dart';
import '../forms/purchase_form.dart';
import '../forms/sale_form.dart';
import '../widgets/movement_tile.dart';
import '../widgets/widgets.dart';
import 'products_screen.dart';

class DashboardScreen extends ConsumerWidget {
  final ValueChanged<int> onGo;
  const DashboardScreen({super.key, required this.onGo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final sales = ref.watch(salesProvider);
    final purchases = ref.watch(purchasesProvider);
    final stock = ref.watch(stockProvider);
    final today = Report.build(period: Period.today, products: products, allSales: sales, allPurchases: purchases);
    final month = Report.build(period: Period.month, products: products, allSales: sales, allPurchases: purchases);
    final recent = [...sales, ...purchases]..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(
        title: const Text('مستلزمات شكري'),
        actions: [
          IconButton(
            tooltip: 'الأصناف والأسعار',
            icon: const Icon(Icons.inventory_2_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductsScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const BrandHeader(),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.add_shopping_cart),
                label: const Text('بيع جديد'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SaleForm())),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.local_shipping_outlined),
                label: const Text('شراء جديد'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PurchaseForm())),
              ),
            ),
          ]),
          const SectionTitle('النهارده'),
          Row(children: [
            Expanded(child: StatTile(label: 'المبيعات', value: money(today.totalSales), icon: Icons.payments_outlined)),
            const SizedBox(width: 12),
            Expanded(child: StatTile(label: 'صافي الربح', value: money(today.totalProfit), icon: Icons.trending_up, color: AppColors.ok)),
          ]),
          const SectionTitle('الشهر ده'),
          Row(children: [
            Expanded(child: StatTile(label: 'المبيعات', value: money(month.totalSales), icon: Icons.account_balance_wallet_outlined)),
            const SizedBox(width: 12),
            Expanded(child: StatTile(label: 'صافي الربح', value: money(month.totalProfit), icon: Icons.auto_graph, color: AppColors.ok)),
          ]),
          const SizedBox(height: 12),
          StatTile(label: 'المشتريات الشهر ده', value: money(month.totalPurchases), icon: Icons.local_shipping_outlined, color: AppColors.goldLight),
          const SectionTitle('المخزن'),
          for (final s in stock.values) ...[
            LuxCard(
              highlight: s.balance > 0,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.inventory_2, color: AppColors.gold),
                  const SizedBox(width: 8),
                  Expanded(child: Text(s.product.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                  Text('${s.balance} ${s.product.unitName}', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700)),
                ]),
                const SizedBox(height: 6),
                Text(s.product.breakdown(s.balance), style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 4),
                Text('قيمة المخزون بالتكلفة: ${money(s.stockValue)} · تكلفة ال${s.product.unitName}: ${money(s.avgUnitCost)}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
              ]),
            ),
            const SizedBox(height: 10),
          ],
          SectionTitle('آخر العمليات', trailing: TextButton(onPressed: () => onGo(4), child: const Text('التقارير'))),
          if (recent.isEmpty)
            const EmptyState(icon: Icons.receipt_long_outlined, text: 'لسه مفيش عمليات.\nابدأ بـ «شراء جديد» علشان البضاعة تدخل المخزن.')
          else
            for (final m in recent.take(8)) MovementTile(movement: m),
        ],
      ),
    );
  }
}
