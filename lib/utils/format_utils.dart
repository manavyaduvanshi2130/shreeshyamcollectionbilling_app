import 'package:intl/intl.dart';

class FormatUtils {
  static String formatCurrency(double amount) {
    final format = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    return format.format(amount);
  }

  static String formatDate(DateTime date) {
    final format = DateFormat('dd/MM/yyyy');
    return format.format(date);
  }

  static String formatDateTime(DateTime dateTime) {
    final format = DateFormat('dd/MM/yyyy HH:mm');
    return format.format(dateTime);
  }

  static String formatMobileNumber(String mobile) {
    if (mobile.length == 10) {
      return '${mobile.substring(0, 5)} ${mobile.substring(5)}';
    }
    return mobile;
  }
}
