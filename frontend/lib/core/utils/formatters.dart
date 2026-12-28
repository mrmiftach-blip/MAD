import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static final _date = DateFormat('yyyy-MM-dd');
  static final _time = DateFormat('HH:mm');
  static final _dateLong = DateFormat('EEEE, d MMMM yyyy', 'id_ID');
  static final _dateShort = DateFormat('d MMM yyyy', 'id_ID');

  /// Format untuk API: 2026-12-05
  static String apiDate(DateTime d) => _date.format(d);

  /// Format untuk API: 06:30
  static String apiTime(DateTime d) => _time.format(d);

  static String longDate(DateTime d) => _dateLong.format(d);
  static String shortDate(DateTime d) => _dateShort.format(d);

  static String num2(num? v) => v == null ? '-' : v.toStringAsFixed(2);
}
