import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/payment.dart';
import '../utils/format_utils.dart';

class PaymentRecordsScreen extends StatefulWidget {
  const PaymentRecordsScreen({super.key});

  @override
  State<PaymentRecordsScreen> createState() => _PaymentRecordsScreenState();
}

class _PaymentRecordsScreenState extends State<PaymentRecordsScreen> {
  List<Payment> _payments = [];
  Map<String, String> _customerNames = {};

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    final payments = await DBHelper.getAllPayments();
    final customers = await DBHelper.getCustomers();
    final customerMap = {for (var c in customers) c.id: c.name};
    setState(() {
      _payments = payments;
      _customerNames = customerMap;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Records'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: _payments.isEmpty
          ? const Center(
              child: Text('No payment records found'),
            )
          : ListView.builder(
              itemCount: _payments.length,
              itemBuilder: (context, index) {
                final payment = _payments[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(_customerNames[payment.customerId] ?? 'Unknown'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Amount: ${FormatUtils.formatCurrency(payment.amount)}'),
                        Text('Date: ${payment.date.toLocal().toString().split(' ')[0]}'),
                      ],
                    ),
                    trailing: Text(payment.type),
                  ),
                );
              },
            ),
    );
  }
}
