import '../../core/constants.dart';

/// مورد
class Supplier {
  final String id;
  final String name;
  final String phone;
  final String notes;
  const Supplier({required this.id, required this.name, this.phone = '', this.notes = ''});

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'phone': phone, 'notes': notes};
  factory Supplier.fromMap(Map m) => Supplier(
      id: m['id'], name: m['name'] ?? '', phone: m['phone'] ?? '', notes: m['notes'] ?? '');
}

/// تاجر (عميل)
class Trader {
  final String id;
  final String name;
  final String phone;
  final String notes;
  const Trader({required this.id, required this.name, this.phone = '', this.notes = ''});

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'phone': phone, 'notes': notes};
  factory Trader.fromMap(Map m) => Trader(
      id: m['id'], name: m['name'] ?? '', phone: m['phone'] ?? '', notes: m['notes'] ?? '');
}

/// صنف: الهاند / العصايا
/// المخزون كله بيتحسب بأصغر وحدة (الهاند الواحد / العصاية الواحدة)
class Product {
  final String id;
  final String name; // الهاند
  final String unitName; // هاند
  final String boxName; // علبة
  final int unitsPerCarton; // 120
  final int unitsPerBox; // 6
  final double cartonCost; // تكلفة الكرتونة من المورد (افتراضي)
  final double priceCarton; // سعر البيع بالكرتونة
  final double priceBox; // سعر البيع بالعلبة
  final double priceUnit; // سعر البيع بالقطعة

  const Product({
    required this.id,
    required this.name,
    required this.unitName,
    this.boxName = 'علبة',
    required this.unitsPerCarton,
    required this.unitsPerBox,
    required this.cartonCost,
    this.priceCarton = 0,
    this.priceBox = 0,
    this.priceUnit = 0,
  });

  int get boxesPerCarton => unitsPerCarton ~/ unitsPerBox;
  double get unitCost => unitsPerCarton == 0 ? 0 : cartonCost / unitsPerCarton;

  /// عدد القطع في الوحدة المختارة
  int factor(UnitType u) => switch (u) {
        UnitType.carton => unitsPerCarton,
        UnitType.box => unitsPerBox,
        UnitType.piece => 1,
      };

  String unitLabel(UnitType u) => switch (u) {
        UnitType.carton => 'كرتونة',
        UnitType.box => boxName,
        UnitType.piece => unitName,
      };

  double defaultPrice(UnitType u) => switch (u) {
        UnitType.carton => priceCarton,
        UnitType.box => priceBox,
        UnitType.piece => priceUnit,
      };

  /// 250 قطعة → "2 كرتونة + 1 علبة + 4 هاند"
  String breakdown(num units) {
    var left = units.round();
    if (left <= 0) return '0 $unitName';
    final c = left ~/ unitsPerCarton;
    left -= c * unitsPerCarton;
    final b = left ~/ unitsPerBox;
    left -= b * unitsPerBox;
    final parts = <String>[
      if (c > 0) '$c كرتونة',
      if (b > 0) '$b $boxName',
      if (left > 0) '$left $unitName',
    ];
    return parts.join(' + ');
  }

  Product copyWith({
    String? name,
    double? cartonCost,
    double? priceCarton,
    double? priceBox,
    double? priceUnit,
  }) =>
      Product(
        id: id,
        name: name ?? this.name,
        unitName: unitName,
        boxName: boxName,
        unitsPerCarton: unitsPerCarton,
        unitsPerBox: unitsPerBox,
        cartonCost: cartonCost ?? this.cartonCost,
        priceCarton: priceCarton ?? this.priceCarton,
        priceBox: priceBox ?? this.priceBox,
        priceUnit: priceUnit ?? this.priceUnit,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'unitName': unitName,
        'boxName': boxName,
        'unitsPerCarton': unitsPerCarton,
        'unitsPerBox': unitsPerBox,
        'cartonCost': cartonCost,
        'priceCarton': priceCarton,
        'priceBox': priceBox,
        'priceUnit': priceUnit,
      };

  factory Product.fromMap(Map m) => Product(
        id: m['id'],
        name: m['name'] ?? '',
        unitName: m['unitName'] ?? '',
        boxName: m['boxName'] ?? 'علبة',
        unitsPerCarton: (m['unitsPerCarton'] ?? 1) as int,
        unitsPerBox: (m['unitsPerBox'] ?? 1) as int,
        cartonCost: (m['cartonCost'] ?? 0).toDouble(),
        priceCarton: (m['priceCarton'] ?? 0).toDouble(),
        priceBox: (m['priceBox'] ?? 0).toDouble(),
        priceUnit: (m['priceUnit'] ?? 0).toDouble(),
      );
}

/// بند مشترك بين الوارد والصادر
abstract class Movement {
  String get id;
  String get productId;
  UnitType get unit;
  double get qty;
  double get total;
  PayMethod get method;
  DateTime get date;
  String get note;
}

/// وارد: شراء من مورد
class Purchase implements Movement {
  @override
  final String id;
  final String supplierId;
  @override
  final String productId;
  @override
  final UnitType unit;
  @override
  final double qty;
  @override
  final double total; // إجمالي التكلفة
  @override
  final PayMethod method;
  @override
  final DateTime date;
  @override
  final String note;
  final int units; // عدد القطع اللي دخلت المخزن

  const Purchase({
    required this.id,
    required this.supplierId,
    required this.productId,
    required this.unit,
    required this.qty,
    required this.total,
    required this.method,
    required this.date,
    required this.units,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'supplierId': supplierId,
        'productId': productId,
        'unit': unit.name,
        'qty': qty,
        'total': total,
        'method': method.name,
        'date': date.toIso8601String(),
        'units': units,
        'note': note,
      };

  factory Purchase.fromMap(Map m) => Purchase(
        id: m['id'],
        supplierId: m['supplierId'] ?? '',
        productId: m['productId'] ?? '',
        unit: UnitTypeX.parse(m['unit']),
        qty: (m['qty'] ?? 0).toDouble(),
        total: (m['total'] ?? 0).toDouble(),
        method: PayMethodX.parse(m['method']),
        date: DateTime.parse(m['date']),
        units: (m['units'] ?? 0) as int,
        note: m['note'] ?? '',
      );
}

/// صادر: بيع لتاجر
class Sale implements Movement {
  @override
  final String id;
  final String traderId;
  @override
  final String productId;
  @override
  final UnitType unit;
  @override
  final double qty;
  final double unitPrice; // سعر الوحدة المختارة
  @override
  final double total; // إجمالي البيع
  final double cost; // تكلفة البضاعة المباعة وقت البيع
  @override
  final PayMethod method;
  @override
  final DateTime date;
  @override
  final String note;
  final int units; // عدد القطع اللي خرجت من المخزن

  const Sale({
    required this.id,
    required this.traderId,
    required this.productId,
    required this.unit,
    required this.qty,
    required this.unitPrice,
    required this.total,
    required this.cost,
    required this.method,
    required this.date,
    required this.units,
    this.note = '',
  });

  double get profit => total - cost;

  Map<String, dynamic> toMap() => {
        'id': id,
        'traderId': traderId,
        'productId': productId,
        'unit': unit.name,
        'qty': qty,
        'unitPrice': unitPrice,
        'total': total,
        'cost': cost,
        'method': method.name,
        'date': date.toIso8601String(),
        'units': units,
        'note': note,
      };

  factory Sale.fromMap(Map m) => Sale(
        id: m['id'],
        traderId: m['traderId'] ?? '',
        productId: m['productId'] ?? '',
        unit: UnitTypeX.parse(m['unit']),
        qty: (m['qty'] ?? 0).toDouble(),
        unitPrice: (m['unitPrice'] ?? 0).toDouble(),
        total: (m['total'] ?? 0).toDouble(),
        cost: (m['cost'] ?? 0).toDouble(),
        method: PayMethodX.parse(m['method']),
        date: DateTime.parse(m['date']),
        units: (m['units'] ?? 0) as int,
        note: m['note'] ?? '',
      );
}
