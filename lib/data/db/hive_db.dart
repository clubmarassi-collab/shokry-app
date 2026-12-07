import 'package:hive_flutter/hive_flutter.dart';

import '../models/models.dart';

/// قاعدة البيانات المحلية (Hive). كل جدول = Box فيه Maps
class HiveDb {
  static const suppliers = 'suppliers';
  static const traders = 'traders';
  static const products = 'products';
  static const purchases = 'purchases';
  static const sales = 'sales';

  static Future<void> init() async {
    await Hive.initFlutter('shokry');
    for (final b in [suppliers, traders, products, purchases, sales]) {
      await Hive.openBox<Map>(b);
    }
    await _seedProducts();
  }

  static Box<Map> box(String name) => Hive.box<Map>(name);

  /// الأصناف الأساسية بتتعمل أول مرة بس
  static Future<void> _seedProducts() async {
    final b = box(products);
    if (b.isNotEmpty) return;
    const hand = Product(
      id: 'hand',
      name: 'الهاند',
      unitName: 'هاند',
      unitsPerCarton: 120,
      unitsPerBox: 6,
      cartonCost: 25000,
    );
    const stick = Product(
      id: 'stick',
      name: 'العصايا',
      unitName: 'عصاية',
      unitsPerCarton: 144,
      unitsPerBox: 4,
      cartonCost: 25000,
    );
    await b.put(hand.id, hand.toMap());
    await b.put(stick.id, stick.toMap());
  }
}
