import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../models/bill.dart';
import '../utils/format_utils.dart';
import 'bill_detail_screen.dart';

class BillHistoryScreen extends StatefulWidget {
  const BillHistoryScreen({super.key});

  @override
  State<BillHistoryScreen> createState() => _BillHistoryScreenState();
}

class _BillHistoryScreenState extends State<BillHistoryScreen> {
  List<Bill> _bills = [];

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  Future<void> _loadBills() async {
    final bills = await DBHelper.getBills();
    setState(() {
      _bills = bills;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill History'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: _bills.isEmpty
          ? const Center(
              child: Text('No bills found'),
            )
          : ListView.builder(
              itemCount: _bills.length,
              itemBuilder: (context, index) {
                final bill = _bills[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(bill.customerName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mobile: ${bill.customerMobile}'),
                        Text('Total: ${FormatUtils.formatCurrency(bill.finalAmount)}'),
                        Text('Date: ${bill.createdAt.toLocal().toString().split(' ')[0]}'),
                      ],
                    ),
                    trailing: Text(bill.paymentMethod),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BillDetailScreen(bill: bill),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
