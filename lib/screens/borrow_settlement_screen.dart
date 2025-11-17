import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../db/db_helper.dart';
import '../models/customer.dart';
import '../models/payment.dart';
import '../utils/format_utils.dart';

class BorrowSettlementScreen extends StatefulWidget {
  const BorrowSettlementScreen({super.key});

  @override
  State<BorrowSettlementScreen> createState() => _BorrowSettlementScreenState();
}

class _BorrowSettlementScreenState extends State<BorrowSettlementScreen> {
  List<Customer> _customers = [];
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    final customers = await DBHelper.getCustomers();
    setState(() {
      _customers = customers.where((c) => c.borrowBalance > 0).toList();
    });
  }

  void _settlePayment(Customer customer) {
    final TextEditingController amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Settle Payment for ${customer.name}'),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Payment Amount'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final amount = double.tryParse(amountController.text) ?? 0.0;
              if (amount > 0 && amount <= customer.borrowBalance) {
                final payment = Payment(
                  id: _uuid.v4(),
                  customerId: customer.id,
                  amount: amount,
                  date: DateTime.now(),
                  type: 'settlement',
                );
                await DBHelper.insertPayment(payment);
                final updatedCustomer = customer.copyWith(borrowBalance: customer.borrowBalance - amount);
                await DBHelper.updateCustomer(updatedCustomer);
                Navigator.pop(context);
                _loadCustomers();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Payment settled successfully!')),
                  );
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid payment amount')),
                  );
                }
              }
            },
            child: const Text('Settle'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Borrow Settlement'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: _customers.isEmpty
          ? const Center(
              child: Text('No outstanding borrow balances'),
            )
          : ListView.builder(
              itemCount: _customers.length,
              itemBuilder: (context, index) {
                final customer = _customers[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(customer.name),
                    subtitle: Text('Mobile: ${customer.mobile}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Balance: ${FormatUtils.formatCurrency(customer.borrowBalance)}',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => _settlePayment(customer),
                          icon: const Icon(Icons.payment, color: Colors.green),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
