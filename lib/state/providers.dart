import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../data/db/hive_db.dart';
import '../data/models/models.dart';

const _uuid = Uuid();
String newId() => _uuid.v4();

/// أساس مشترك لكل جدول: بيقرا من Hive ويحدّث الشاشات بعد أي حفظ
abstract class BoxNotifier<T> extends Notifier<List<T>> {
  String get boxName;
  T fromMap(Map m);
  Map<String, dynamic> toMap(T item);
  String idOf(T item);

  Box<Map> get _box => HiveDb.box(boxName);

  @override
  List<T> build() => _read();

  List<T> _read() => _box.values.map(fromMap).toList();

  Future<void> save(T item) async {
    await _box.put(idOf(item), toMap(item));
    state = _read();
  }

  Future<void> remove(String id) async {
    await _box.delete(id);
    state = _read();
  }

  T? byId(String id) {
    for (final x in state) {
      if (idOf(x) == id) return x;
    }
    return null;
  }
}

class SuppliersNotifier extends BoxNotifier<Supplier> {
  @override
  String get boxName => HiveDb.suppliers;
  @override
  Supplier fromMap(Map m) => Supplier.fromMap(m);
  @override
  Map<String, dynamic> toMap(Supplier i) => i.toMap();
  @override
  String idOf(Supplier i) => i.id;
}

class TradersNotifier extends BoxNotifier<Trader> {
  @override
  String get boxName => HiveDb.traders;
  @override
  Trader fromMap(Map m) => Trader.fromMap(m);
  @override
  Map<String, dynamic> toMap(Trader i) => i.toMap();
  @override
  String idOf(Trader i) => i.id;
}

class ProductsNotifier extends BoxNotifier<Product> {
  @override
  String get boxName => HiveDb.products;
  @override
  Product fromMap(Map m) => Product.fromMap(m);
  @override
  Map<String, dynamic> toMap(Product i) => i.toMap();
  @override
  String idOf(Product i) => i.id;
}

class PurchasesNotifier extends BoxNotifier<Purchase> {
  @override
  String get boxName => HiveDb.purchases;
  @override
  Purchase fromMap(Map m) => Purchase.fromMap(m);
  @override
  Map<String, dynamic> toMap(Purchase i) => i.toMap();
  @override
  String idOf(Purchase i) => i.id;
}

class SalesNotifier extends BoxNotifier<Sale> {
  @override
  String get boxName => HiveDb.sales;
  @override
  Sale fromMap(Map m) => Sale.fromMap(m);
  @override
  Map<String, dynamic> toMap(Sale i) => i.toMap();
  @override
  String idOf(Sale i) => i.id;
}

final suppliersProvider =
    NotifierProvider<SuppliersNotifier, List<Supplier>>(SuppliersNotifier.new);
final tradersProvider =
    NotifierProvider<TradersNotifier, List<Trader>>(TradersNotifier.new);
final productsProvider =
    NotifierProvider<ProductsNotifier, List<Product>>(ProductsNotifier.new);
final purchasesProvider =
    NotifierProvider<PurchasesNotifier, List<Purchase>>(PurchasesNotifier.new);
final salesProvider =
    NotifierProvider<SalesNotifier, List<Sale>>(SalesNotifier.new);

/// حالة المخزن لكل صنف
class StockInfo {
  final Product product;
  final int inUnits; // اللي دخل
  final int outUnits; // اللي خرج
  final double avgUnitCost; // متوسط تكلفة القطعة
  const StockInfo(this.product, this.inUnits, this.outUnits, this.avgUnitCost);

  int get balance => inUnits - outUnits;
  double get stockValue => balance * avgUnitCost;
}

final stockProvider = Provider<Map<String, StockInfo>>((ref) {
  final products = ref.watch(productsProvider);
  final purchases = ref.watch(purchasesProvider);
  final sales = ref.watch(salesProvider);
  final out = <String, StockInfo>{};
  for (final p in products) {
    final buys = purchases.where((x) => x.productId == p.id);
    final inUnits = buys.fold<int>(0, (t, x) => t + x.units);
    final inCost = buys.fold<double>(0, (t, x) => t + x.total);
    final outUnits = sales
        .where((x) => x.productId == p.id)
        .fold<int>(0, (t, x) => t + x.units);
    // متوسط التكلفة من المشتريات الفعلية، ولو مفيش لسه: تكلفة الكرتونة ÷ عدد القطع
    final avg = inUnits > 0 ? inCost / inUnits : p.unitCost;
    out[p.id] = StockInfo(p, inUnits, outUnits, avg);
  }
  return out;
});
