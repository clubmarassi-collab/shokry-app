import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/constants.dart';
import '../../core/format.dart';
import '../../services/report_service.dart';
import '../../services/whatsapp_service.dart';
import '../../state/providers.dart';
import '../widgets/widgets.dart';

/// التقارير: التكلفة والمبيعات والأرباح — إجمالي وتفصيلي
class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  Period _period = Period.month;

  @override
  Widget build(BuildContext context) {
    ref.watch(tradersProvider);
    final r = Report.build(
      period: _period,
      products: ref.watch(productsProvider),
      allSales: ref.watch(salesProvider),
      allPurchases: ref.watch(purchasesProvider),
    );
    String traderName(String id) => ref.read(tradersProvider.notifier).byId(id)?.name ?? 'تاجر محذوف';

    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير'),
        actions: [
          IconButton(
            tooltip: 'ابعت التقرير واتساب',
            icon: const Icon(Icons.share, color: AppColors.gold),
            onPressed: () => WhatsAppService.send(WhatsAppService.reportText(r, traderName)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ChoiceRow<Period>(values: Period.values, selected: _period, label: (p) => p.label, onChanged: (p) => setState(() => _period = p)),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: StatTile(label: 'المبيعات', value: money(r.totalSales), icon: Icons.payments_outlined)),
            const SizedBox(width: 12),
            Expanded(child: StatTile(label: 'التكلفة', value: money(r.totalCost), icon: Icons.inventory_outlined, color: AppColors.goldLight)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: StatTile(label: 'صافي الربح', value: money(r.totalProfit), icon: Icons.trending_up, color: AppColors.ok)),
            const SizedBox(width: 12),
            Expanded(child: StatTile(label: 'نسبة الربح', value: '${r.margin.toStringAsFixed(1)}%', icon: Icons.percent, color: AppColors.ok)),
          ]),
          const SizedBox(height: 12),
          StatTile(label: 'المشتريات (الوارد)', value: money(r.totalPurchases), icon: Icons.local_shipping_outlined, color: AppColors.goldLight),

          const SectionTitle('تفصيل حسب الصنف'),
          for (final l in r.byProduct.values) ...[
            LuxCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.product.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.gold)),
                const SizedBox(height: 8),
                _kv('اتباع', l.product.breakdown(l.soldUnits)),
                _kv('المبيعات', money(l.sales)),
                _kv('التكلفة', money(l.cost)),
                _kv('الربح', money(l.profit), color: AppColors.ok),
                const Divider(height: 18),
                _kv('اتشرى', l.product.breakdown(l.boughtUnits)),
                _kv('المشتريات', money(l.purchases)),
              ]),
            ),
            const SizedBox(height: 10),
          ],

          const SectionTitle('المبيعات حسب طريقة الدفع'),
          LuxCard(child: Column(children: [for (final m in PayMethod.values) _kv(m.label, money(r.salesByMethod[m] ?? 0))])),

          const SectionTitle('المشتريات حسب طريقة الدفع'),
          LuxCard(child: Column(children: [for (final m in PayMethod.values) _kv(m.label, money(r.purchasesByMethod[m] ?? 0))])),

          const SectionTitle('حسب التاجر'),
          if (r.salesByTrader.isEmpty)
            const EmptyState(icon: Icons.people_outline, text: 'مفيش مبيعات في الفترة دي')
          else
            LuxCard(
              child: Column(children: [
                for (final e in (r.salesByTrader.entries.toList()..sort((a, b) => b.value.compareTo(a.value))))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      Expanded(child: Text(traderName(e.key), style: const TextStyle(fontWeight: FontWeight.w700))),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(money(e.value), style: const TextStyle(fontWeight: FontWeight.w800)),
                        Text('ربح ${money(r.profitByTrader[e.key] ?? 0)}', style: const TextStyle(color: AppColors.ok, fontSize: 12)),
                      ]),
                    ]),
                  ),
              ]),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            icon: const Icon(Icons.send),
            label: Text('ابعت تقرير «${_period.label}» واتساب'),
            onPressed: () => WhatsAppService.send(WhatsAppService.reportText(r, traderName)),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(k, style: const TextStyle(color: AppColors.muted))),
          Text(v, style: TextStyle(fontWeight: FontWeight.w700, color: color ?? AppColors.text)),
        ]),
      );
}
