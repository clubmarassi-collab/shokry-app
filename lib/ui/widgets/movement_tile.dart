import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/constants.dart';
import '../../core/format.dart';
import '../../data/models/models.dart';
import '../../services/whatsapp_service.dart';
import '../../state/providers.dart';
import 'widgets.dart';

/// سطر عملية (بيع أو شراء) — بالضغط تظهر التفاصيل وزرار الواتساب
class MovementTile extends ConsumerWidget {
  final Movement movement;
  const MovementTile({super.key, required this.movement});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = movement;
    final sale = m is Sale ? m : null;
    final buy = m is Purchase ? m : null;
    final isSale = sale != null;
    ref.watch(productsProvider);
    ref.watch(tradersProvider);
    ref.watch(suppliersProvider);
    final product = ref.read(productsProvider.notifier).byId(m.productId);
    final who = sale != null
        ? ref.read(tradersProvider.notifier).byId(sale.traderId)?.name
        : ref.read(suppliersProvider.notifier).byId(buy!.supplierId)?.name;
    final color = isSale ? AppColors.ok : AppColors.goldLight;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LuxCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => _details(context, ref),
        child: Row(children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: color.withOpacity(.12),
            child: Icon(isSale ? Icons.north_east : Icons.south_west, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${who ?? (isSale ? 'تاجر' : 'مورد')} · ${product?.name ?? ''}',
                  style: const TextStyle(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
              Text('${qty(m.qty)} ${product?.unitLabel(m.unit) ?? ''} · ${m.method.label} · ${dateShort(m.date)}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(money(m.total), style: TextStyle(fontWeight: FontWeight.w800, color: color)),
            if (sale != null) Text('ربح ${money(sale.profit)}', style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
          ]),
        ]),
      ),
    );
  }

  void _details(BuildContext context, WidgetRef ref) {
    final m = movement;
    final product = ref.read(productsProvider.notifier).byId(m.productId);
    if (product == null) return;
    final sale = m is Sale ? m : null;
    final buy = m is Purchase ? m : null;
    final isSale = sale != null;
    final trader = sale != null ? ref.read(tradersProvider.notifier).byId(sale.traderId) : null;
    final supplier = buy != null ? ref.read(suppliersProvider.notifier).byId(buy.supplierId) : null;
    final text = sale != null
        ? WhatsAppService.saleText(sale, product, trader)
        : WhatsAppService.purchaseText(buy!, product, supplier);
    final phone = (sale != null ? trader?.phone : supplier?.phone) ?? '';

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.navy2,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(isSale ? 'تفاصيل البيع' : 'تفاصيل الشراء',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.gold)),
          const SizedBox(height: 12),
          Text(text, style: const TextStyle(height: 1.7)),
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.send),
            label: const Text('ابعت على واتساب'),
            onPressed: () => WhatsAppService.send(text, phone: phone),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.delete_outline, color: AppColors.bad),
            label: const Text('حذف العملية', style: TextStyle(color: AppColors.bad)),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('حذف العملية؟'),
                  content: const Text('هتتشال من الحسابات والمخزن ومش هترجع.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('لأ')),
                    TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('احذف', style: TextStyle(color: AppColors.bad))),
                  ],
                ),
              );
              if (ok != true) return;
              if (isSale) {
                await ref.read(salesProvider.notifier).remove(m.id);
              } else {
                await ref.read(purchasesProvider.notifier).remove(m.id);
              }
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ]),
      ),
    );
  }
}
