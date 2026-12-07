/// طرق الدفع
enum PayMethod { cash, instapay, wallet, bank }

extension PayMethodX on PayMethod {
  String get label => switch (this) {
        PayMethod.cash => 'كاش',
        PayMethod.instapay => 'إنستاباي',
        PayMethod.wallet => 'محفظة',
        PayMethod.bank => 'تحويل بنكي',
      };
  static PayMethod parse(String? s) =>
      PayMethod.values.firstWhere((e) => e.name == s, orElse: () => PayMethod.cash);
}

/// وحدة البيع أو الشراء
enum UnitType { carton, box, piece }

extension UnitTypeX on UnitType {
  static UnitType parse(String? s) =>
      UnitType.values.firstWhere((e) => e.name == s, orElse: () => UnitType.carton);
}
