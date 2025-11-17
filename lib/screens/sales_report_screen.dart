import 'package:flutter/material.dart';
import '../db/db_helper.dart';
import '../utils/format_utils.dart';

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  double _totalSales = 0.0;
  double _totalDiscount = 0.0;
  double _totalFinal = 0.0;
  int _totalBills = 0;

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    final bills = await DBHelper.getBills();
    double totalSales = 0.0;
    double totalDiscount = 0.0;
    double totalFinal = 0.0;

    for (var bill in bills) {
      totalSales += bill.totalAmount;
      totalDiscount += bill.discount;
      totalFinal += bill.finalAmount;
    }

    setState(() {
      _totalSales = totalSales;
      _totalDiscount = totalDiscount;
      _totalFinal = totalFinal;
      _totalBills = bills.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Report'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Total Bills: $_totalBills',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Sales:'),
                        Text(FormatUtils.formatCurrency(_totalSales)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Discount:'),
                        Text(FormatUtils.formatCurrency(_totalDiscount)),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Net Sales:',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          FormatUtils.formatCurrency(_totalFinal),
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
          ],
        ),
      ),
    );
  }
}
