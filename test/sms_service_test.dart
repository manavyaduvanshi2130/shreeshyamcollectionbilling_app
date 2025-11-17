import 'package:flutter_test/flutter_test.dart';
import 'package:shreeshyamcollection/models/bill.dart';
import 'package:shreeshyamcollection/models/product.dart';
import 'package:shreeshyamcollection/services/sms_service.dart';
import 'package:uuid/uuid.dart';

void main() {
  group('SmsService Tests', () {
    test('buildSmsMessage should format message correctly', () {
      // Create a test bill
      final uuid = const Uuid();
      final bill = Bill(
        id: uuid.v4(),
        customerName: 'John Doe',
        customerMobile: '9876543210',
        products: [
          Product(name: 'Product A', quantity: 2, rate: 100.0),
          Product(name: 'Product B', quantity: 1, rate: 200.0),
        ],
        totalAmount: 400.0,
        discount: 20.0,
        paymentMethod: 'Cash',
        createdAt: DateTime.now(),
      );

      // Build SMS message
      final message = SmsService.buildSmsMessage(bill);

      // Verify message contains expected content
      expect(message, contains('SHREE SHYAM COLLECTION BAGAWAS'));
      expect(message, contains('Ashish Yadav Mob: 8209129014'));
      expect(message, contains('Dear John Doe'));
      expect(message, contains('Product A - 2 x ₹100.00 = ₹200.00'));
      expect(message, contains('Product B - 1 x ₹200.00 = ₹200.00'));
      expect(message, contains('Total Amount: ₹400.00'));
      expect(message, contains('Discount: ₹20.00'));
      expect(message, contains('Final Amount: ₹380.00'));
      expect(message, contains('Payment Method: Cash'));
      expect(message, contains('Thank you for your business!'));
    });

    test('buildSmsMessage should handle bill without discount', () {
      // Create a test bill without discount
      final uuid = const Uuid();
      final bill = Bill(
        id: uuid.v4(),
        customerName: 'Jane Smith',
        customerMobile: '9876543211',
        products: [
          Product(name: 'Item X', quantity: 3, rate: 50.0),
        ],
        totalAmount: 150.0,
        discount: 0.0,
        paymentMethod: 'Online',
        createdAt: DateTime.now(),
      );

      // Build SMS message
      final message = SmsService.buildSmsMessage(bill);

      // Verify message doesn't contain discount info
      expect(message, contains('Total Amount: ₹150.00'));
      expect(message, isNot(contains('Discount:')));
      expect(message, isNot(contains('Final Amount:')));
      expect(message, contains('Payment Method: Online'));
    });
  });
}
