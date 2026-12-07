import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/format.dart';
import '../../data/models/models.dart';
import '../../services/whatsapp_service.dart';
import '../../state/providers.dart';
import '../forms/contact_dialog.dart';
import '../widgets/widgets.dart';

/// الحسابات: التجار والموردين
class ContactsScreen extends ConsumerWidget {
  const ContactsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('الحسابات'),
          bottom: const TabBar(
            indicatorColor: AppColors.gold,
            labelColor: AppColors.gold,
            unselectedLabelColor: AppColors.muted,
            tabs: [Tab(text: 'التجار'), Tab(text: 'الموردين')],
          ),
        ),
        body: const TabBarView(children: [_TradersTab(), _SuppliersTab()]),
      ),
    );
  }
}

class _TradersTab extends ConsumerWidget {
  const _TradersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final traders = ref.watch(tradersProvider);
    final sales = ref.watch(salesProvider);
    return _ContactList(
      empty: 'لسه مفيش تجار. دوس «إضافة تاجر».',
      addLabel: 'إضافة تاجر',
      items: [
        for (final t in traders)
          _Row(
            id: t.id,
            name: t.name,
            phone: t.phone,
            notes: t.notes,
            line1: 'اشترى بـ ${money(sales.where((s) => s.traderId == t.id).fold<double>(0, (a, s) => a + s.total))}',
            line2: 'ربحك منه ${money(sales.where((s) => s.traderId == t.id).fold<double>(0, (a, s) => a + s.profit))}',
          ),
      ],
      onAdd: () async {
        final r = await showContactDialog(context, title: 'تاجر جديد');
        if (r != null) await ref.read(tradersProvider.notifier).save(Trader(id: newId(), name: r.name, phone: r.phone, notes: r.notes));
      },
      onEdit: (row) async {
        final r = await showContactDialog(context, title: 'تعديل تاجر', name: row.name, phone: row.phone, notes: row.notes);
        if (r != null) await ref.read(tradersProvider.notifier).save(Trader(id: row.id, name: r.name, phone: r.phone, notes: r.notes));
      },
      onDelete: (row) => ref.read(tradersProvider.notifier).remove(row.id),
    );
  }
}

class _SuppliersTab extends ConsumerWidget {
  const _SuppliersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suppliers = ref.watch(suppliersProvider);
    final purchases = ref.watch(purchasesProvider);
    return _ContactList(
      empty: 'لسه مفيش موردين. دوس «إضافة مورد».',
      addLabel: 'إضافة مورد',
      items: [
        for (final s in suppliers)
          _Row(
            id: s.id,
            name: s.name,
            phone: s.phone,
            notes: s.notes,
            line1: 'اشتريت منه بـ ${money(purchases.where((p) => p.supplierId == s.id).fold<double>(0, (a, p) => a + p.total))}',
            line2: '${purchases.where((p) => p.supplierId == s.id).length} عملية',
          ),
      ],
      onAdd: () async {
        final r = await showContactDialog(context, title: 'مورد جديد');
        if (r != null) await ref.read(suppliersProvider.notifier).save(Supplier(id: newId(), name: r.name, phone: r.phone, notes: r.notes));
      },
      onEdit: (row) async {
        final r = await showContactDialog(context, title: 'تعديل مورد', name: row.name, phone: row.phone, notes: row.notes);
        if (r != null) await ref.read(suppliersProvider.notifier).save(Supplier(id: row.id, name: r.name, phone: r.phone, notes: r.notes));
      },
      onDelete: (row) => ref.read(suppliersProvider.notifier).remove(row.id),
    );
  }
}

class _Row {
  final String id, name, phone, notes, line1, line2;
  const _Row({required this.id, required this.name, required this.phone, required this.notes, required this.line1, required this.line2});
}

class _ContactList extends StatelessWidget {
  final List<_Row> items;
  final String empty, addLabel;
  final VoidCallback onAdd;
  final ValueChanged<_Row> onEdit;
  final ValueChanged<_Row> onDelete;
  const _ContactList({required this.items, required this.empty, required this.addLabel, required this.onAdd, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(onPressed: onAdd, icon: const Icon(Icons.add), label: Text(addLabel)),
      body: items.isEmpty
          ? ListView(children: [EmptyState(icon: Icons.people_outline, text: empty)])
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final r = items[i];
                return LuxCard(
                  onTap: () => onEdit(r),
                  child: Row(children: [
                    CircleAvatar(
                      backgroundColor: AppColors.gold.withOpacity(.15),
                      child: Text(r.name.isEmpty ? '?' : r.name.characters.first, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(r.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        if (r.phone.isNotEmpty) Text(r.phone, textDirection: TextDirection.ltr, style: const TextStyle(color: AppColors.muted, fontSize: 12.5)),
                        Text('${r.line1} · ${r.line2}', style: const TextStyle(fontSize: 12.5)),
                        if (r.notes.isNotEmpty) Text(r.notes, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                      ]),
                    ),
                    if (r.phone.isNotEmpty)
                      IconButton(
                        tooltip: 'واتساب',
                        icon: const Icon(Icons.chat, color: AppColors.ok),
                        onPressed: () => WhatsAppService.send('السلام عليكم يا ${r.name} 👋\n✨ مستلزمات شكري ✨', phone: r.phone),
                      ),
                    PopupMenuButton<String>(
                      onSelected: (v) async {
                        if (v == 'del') {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: Text('حذف ${r.name}؟'),
                              content: const Text('العمليات القديمة هتفضل في التقارير.'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('لأ')),
                                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('احذف', style: TextStyle(color: AppColors.bad))),
                              ],
                            ),
                          );
                          if (ok == true) onDelete(r);
                        } else {
                          onEdit(r);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('تعديل')),
                        PopupMenuItem(value: 'del', child: Text('حذف')),
                      ],
                    ),
                  ]),
                );
              },
            ),
    );
  }
}
