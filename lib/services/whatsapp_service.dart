import 'package:url_launcher/url_launcher.dart';

import '../core/constants.dart';
import '../core/format.dart';
import '../data/models/models.dart';
import 'report_service.dart';

/// بيجهّز نص مرتب ويفتح الواتساب عليه
class WhatsAppService {
  static const _brand = '✨ مستلزمات شكري ✨';

  static Future<bool> send(String text, {String phone = ''}) async {
    final p = waPhone(phone);
    final enc = Uri.encodeComponent(text);
    final uri = Uri.parse(p.isEmpty ? 'https://wa.me/?text=$enc' : 'https://wa.me/$p?text=$enc');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static String saleText(Sale s, Product p, Trader? t) => [
        _brand,
        '🧾 فاتورة بيع',
        '',
        '👤 التاجر: ${t?.name ?? '-'}',
        '📦 الصنف: ${p.name}',
        '🔢 الكمية: ${qty(s.qty)} ${p.unitLabel(s.unit)}  (${p.breakdown(s.units)})',
        '💵 السعر: ${money(s.unitPrice)} لل${p.unitLabel(s.unit)}',
        '💰 الإجمالي: ${money(s.total)}',
        '💳 طريقة الدفع: ${s.method.label}',
        '🕒 ${dateTime(s.date)}',
        if (s.note.isNotEmpty) '📝 ${s.note}',
        '',
        'شكرًا لتعاملكم معانا 🤝',
      ].join('\n');

  static String purchaseText(Purchase x, Product p, Supplier? s) => [
        _brand,
        '📥 إذن استلام بضاعة',
        '',
        '🏭 المورد: ${s?.name ?? '-'}',
        '📦 الصنف: ${p.name}',
        '🔢 الكمية: ${qty(x.qty)} ${p.unitLabel(x.unit)}  (${p.breakdown(x.units)})',
        '💰 الإجمالي: ${money(x.total)}',
        '💳 طريقة الدفع: ${x.method.label}',
        '🕒 ${dateTime(x.date)}',
        if (x.note.isNotEmpty) '📝 ${x.note}',
      ].join('\n');

  static String reportText(Report r, String Function(String) traderName) {
    final lines = <String>[
      _brand,
      '📊 تقرير: ${r.period.label}',
      '',
      '💰 المبيعات: ${money(r.totalSales)}',
      '📦 تكلفة البضاعة المباعة: ${money(r.totalCost)}',
      '✅ صافي الربح: ${money(r.totalProfit)} (${r.margin.toStringAsFixed(1)}%)',
      '📥 المشتريات: ${money(r.totalPurchases)}',
      '',
      '— حسب الصنف —',
    ];
    for (final l in r.byProduct.values) {
      if (l.soldUnits == 0 && l.boughtUnits == 0) continue;
      lines.add('• ${l.product.name}: بيع ${l.product.breakdown(l.soldUnits)} = ${money(l.sales)} · ربح ${money(l.profit)}');
    }
    if (r.salesByMethod.isNotEmpty) {
      lines
        ..add('')
        ..add('— المبيعات حسب طريقة الدفع —');
      r.salesByMethod.forEach((k, v) => lines.add('• ${k.label}: ${money(v)}'));
    }
    if (r.salesByTrader.isNotEmpty) {
      lines
        ..add('')
        ..add('— أكبر التجار —');
      final top = r.salesByTrader.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      for (final e in top.take(5)) {
        lines.add('• ${traderName(e.key)}: ${money(e.value)}');
      }
    }
    return lines.join('\n');
  }
}
