import 'package:flutter/material.dart';
import '../models/bill.dart';
import '../utils/format_utils.dart';
import '../widgets/bill_item_tile.dart';
import '../services/sms_service.dart';

class BillDetailScreen extends StatefulWidget {
  final Bill bill;

  const BillDetailScreen({super.key, required this.bill});

  @override
  State<BillDetailScreen> createState() => _BillDetailScreenState();
}

class _BillDetailScreenState extends State<BillDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final bill = widget.bill;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill Details'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Customer Details
            Text(
              'Customer Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Name: ${bill.customerName}'),
                    const SizedBox(height: 8),
                    Text('Mobile: ${bill.customerMobile}'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Products
            Text(
              'Products',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: bill.products.length,
              itemBuilder: (context, index) {
                final product = bill.products[index];
                return BillItemTile(
                  product: {
                    'name': product.name,
                    'quantity': product.quantity,
                    'rate': product.rate,
                    'amount': product.amount,
                  },
                  onRemove: null, // Read-only
                );
              },
            ),

            const SizedBox(height: 32),

            // Payment Details
            Text(
              'Payment Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Payment Method: ${bill.paymentMethod}'),
                    if (bill.paymentMethod == 'Borrow') ...[
                      const SizedBox(height: 8),
                      Text('Amount Paid: ${FormatUtils.formatCurrency(bill.amountPaid)}'),
                      const SizedBox(height: 8),
                      Text('Borrowed Amount: ${FormatUtils.formatCurrency(bill.borrowedAmount)}'),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Total Summary
            Text(
              'Total Summary',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount:'),
                        Text(FormatUtils.formatCurrency(bill.totalAmount)),
                      ],
                    ),
                    if (bill.discount > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Discount (${bill.discount}%):'),
                          Text('-${FormatUtils.formatCurrency(bill.discount)}'),
                        ],
                      ),
                    ],
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Final Amount:',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          FormatUtils.formatCurrency(bill.finalAmount),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Bill Date
            Text(
              'Bill Date: ${bill.createdAt.toLocal().toString().split(' ')[0]}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),

            const SizedBox(height: 32),

            // Send SMS Button
            Center(
              child: ElevatedButton.icon(
                onPressed: () async {
                  try {
                    await SmsService.sendBillSms(bill);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('SMS sent successfully')),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to send SMS: $e')),
                    );
                  }
                },
                icon: const Icon(Icons.send),
                label: const Text('Send Bill SMS'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
