import 'package:intl/intl.dart';

class Formatters {
  static String money(num amount, String currency) => '$currency ${amount.toStringAsFixed(0)}';
  static String date(DateTime d) => DateFormat('d MMM yyyy').format(d.toLocal());
  static String dateTime(DateTime d) => DateFormat('d MMM yyyy, h:mm a').format(d.toLocal());
  static String time(DateTime d) => DateFormat('h:mm a').format(d.toLocal());
  static String dayDate(DateTime d) => DateFormat('EEE, d MMM').format(d.toLocal());
  static String shortDate(DateTime d) => DateFormat('d MMM').format(d.toLocal());
  static String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);
}
