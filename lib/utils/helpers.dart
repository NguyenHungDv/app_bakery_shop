import 'package:intl/intl.dart';

class Helpers {
  static String formatCurrency(double amount) {
    final format = NumberFormat.currency(locale: 'vi', symbol: 'đ');
    return format.format(amount);
  }

  static String formatDate(String iso8601String) {
    try {
      final date = DateTime.parse(iso8601String);
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    } catch (e) {
      return iso8601String;
    }
  }
}
