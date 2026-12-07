import 'package:intl/intl.dart';

final _money = NumberFormat('#,##0.##', 'en');
final _qty = NumberFormat('#,##0.##', 'en');

/// 25000 → "25,000 ج"
String money(num v) => '${_money.format(v)} ج';
String qty(num v) => _qty.format(v);

String dateTime(DateTime d) => DateFormat('EEEE d MMMM yyyy – h:mm a', 'ar').format(d);
String dateShort(DateTime d) => DateFormat('d/M/yyyy – h:mm a', 'ar').format(d);
String dayLabel(DateTime d) => DateFormat('EEEE d MMMM', 'ar').format(d);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// رقم مصري للواتساب: 01012345678 → 201012345678
String waPhone(String raw) {
  var d = raw.replaceAll(RegExp(r'[^0-9]'), '');
  if (d.startsWith('00')) d = d.substring(2);
  if (d.startsWith('0') && d.length == 11) d = '2$d';
  return d;
}
