import 'package:url_launcher/url_launcher.dart';
import '../constants/app_constants.dart';
import '../models/bill.dart';
import '../utils/format_utils.dart';

class SmsService {
  static Future<void> sendBillSms(Bill bill) async {
    String message = buildSmsMessage(bill);

    String smsUriString = 'sms:${bill.customerMobile}?body=${Uri.encodeComponent(message)}';

    final Uri smsUri = Uri.parse(smsUriString);

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    } else {
      throw 'Could not launch SMS app';
    }
  }

  static String buildSmsMessage(Bill bill) {
    StringBuffer buffer = StringBuffer();

    buffer.writeln(shopName);
    buffer.writeln('$ownerName , Mob:$ownerMobile');
    buffer.writeln();
    buffer.writeln('Dear Sir/Ma\'am,');
    buffer.writeln('                         Your Bill details:-');

    for (int i = 0; i < bill.products.length; i++) {
      var product = bill.products[i];
      buffer.writeln('${i + 1}. ${product.name}: ${product.quantity} x ${FormatUtils.formatCurrency(product.rate)} = ${FormatUtils.formatCurrency(product.amount)}');
    }

    buffer.writeln();
    buffer.writeln('Total Amount: ${FormatUtils.formatCurrency(bill.totalAmount)}');

    if (bill.discount > 0) {
      buffer.writeln('Discount: ${FormatUtils.formatCurrency(bill.discount)}');
    }

    buffer.writeln('Final Amount: ${FormatUtils.formatCurrency(bill.finalAmount)}');
    buffer.writeln();
    buffer.writeln('Payment Status: ${bill.paymentMethod}');
    if (bill.paymentMethod == 'Borrow') {
      buffer.writeln('Amount Paid: ${FormatUtils.formatCurrency(bill.amountPaid)}');
      buffer.writeln('Borrowed Amount: ${FormatUtils.formatCurrency(bill.borrowedAmount)}');
    }
    buffer.writeln();
    buffer.writeln('Thank You Visit Again !!!');

    return buffer.toString();
  }
}
