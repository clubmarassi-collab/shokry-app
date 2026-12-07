import '../core/constants.dart';
import '../data/models/models.dart';

enum Period { today, week, month, all }

extension PeriodX on Period {
  String get label => switch (this) {
        Period.today => 'النهارده',
        Period.week => 'آخر 7 أيام',
        Period.month => 'الشهر ده',
        Period.all => 'الكل',
      };

  bool contains(DateTime d, [DateTime? now]) {
    final n = now ?? DateTime.now();
    final startToday = DateTime(n.year, n.month, n.day);
    return switch (this) {
      Period.today => !d.isBefore(startToday),
      Period.week => !d.isBefore(startToday.subtract(const Duration(days: 6))),
      Period.month => d.year == n.year && d.month == n.month,
      Period.all => true,
    };
  }
}

class ProductLine {
  final Product product;
  int soldUnits = 0;
  double sales = 0, cost = 0;
  int boughtUnits = 0;
  double purchases = 0;
  ProductLine(this.product);
  double get profit => sales - cost;
}

/// تقرير فترة: مبيعات، تكلفة، أرباح، مشتريات — إجمالي وتفصيلي
class Report {
  final Period period;
  final List<Sale> sales;
  final List<Purchase> purchases;
  final Map<String, ProductLine> byProduct;
  final Map<PayMethod, double> salesByMethod;
  final Map<PayMethod, double> purchasesByMethod;
  final Map<String, double> salesByTrader; // traderId → إجمالي
  final Map<String, double> profitByTrader;

  Report._(this.period, this.sales, this.purchases, this.byProduct,
      this.salesByMethod, this.purchasesByMethod, this.salesByTrader, this.profitByTrader);

  double get totalSales => sales.fold(0, (t, x) => t + x.total);
  double get totalCost => sales.fold(0, (t, x) => t + x.cost);
  double get totalProfit => totalSales - totalCost;
  double get totalPurchases => purchases.fold(0, (t, x) => t + x.total);
  double get margin => totalSales == 0 ? 0 : totalProfit / totalSales * 100;

  static Report build({
    required Period period,
    required List<Product> products,
    required List<Sale> allSales,
    required List<Purchase> allPurchases,
  }) {
    final s = allSales.where((x) => period.contains(x.date)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final p = allPurchases.where((x) => period.contains(x.date)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final byP = {for (final pr in products) pr.id: ProductLine(pr)};
    final sm = <PayMethod, double>{}, pm = <PayMethod, double>{};
    final st = <String, double>{}, pt = <String, double>{};
    for (final x in s) {
      final l = byP[x.productId];
      if (l != null) {
        l.soldUnits += x.units;
        l.sales += x.total;
        l.cost += x.cost;
      }
      sm[x.method] = (sm[x.method] ?? 0) + x.total;
      st[x.traderId] = (st[x.traderId] ?? 0) + x.total;
      pt[x.traderId] = (pt[x.traderId] ?? 0) + x.profit;
    }
    for (final x in p) {
      final l = byP[x.productId];
      if (l != null) {
        l.boughtUnits += x.units;
        l.purchases += x.total;
      }
      pm[x.method] = (pm[x.method] ?? 0) + x.total;
    }
    return Report._(period, s, p, byP, sm, pm, st, pt);
  }
}
