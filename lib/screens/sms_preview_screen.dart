import 'package:flutter/material.dart';
import '../models/bill.dart';
import '../models/product.dart';
import '../services/sms_service.dart';
import 'package:uuid/uuid.dart';

class SmsPreviewScreen extends StatelessWidget {
  const SmsPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Create a sample bill for preview
    const uuid = Uuid();
    final sampleBill = Bill(
      id: uuid.v4(),
      customerName: 'Sample Customer',
      customerMobile: '9876543210',
      products: [
        Product(name: 'Sample Product A', quantity: 2, rate: 100.0),
        Product(name: 'Sample Product B', quantity: 1, rate: 200.0),
      ],
      totalAmount: 400.0,
      discount: 20.0,
      paymentMethod: 'Cash',
      createdAt: DateTime.now(),
    );

    final message = SmsService.buildSmsMessage(sampleBill);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Preview'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Sample SMS Message:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  message,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Send SMS
                SmsService.sendBillSms(sampleBill);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('SMS sent')),
                );
              },
              child: const Text('Send Sample SMS'),
            ),
          ],
        ),
      ),
    );
  }
}
