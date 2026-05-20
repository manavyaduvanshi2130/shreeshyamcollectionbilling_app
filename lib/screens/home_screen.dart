import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MY BILL BOOK'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Theme.of(
              context,
            ).primaryColor.withAlpha((0.1 * 255).round()),
            child: Column(
              children: [
                Text(
                  shopName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  ownerName,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Mobile: $ownerMobile',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          // Menu Grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [
                  _buildMenuCard(
                    context,
                    'Create Bill',
                    Icons.add_shopping_cart,
                    Colors.blue,
                    () => Navigator.pushNamed(context, '/add-bill'),
                  ),
                  _buildMenuCard(
                    context,
                    'Bill History',
                    Icons.history,
                    Colors.green,
                    () => Navigator.pushNamed(context, '/bill-history'),
                  ),
                  _buildMenuCard(
                    context,
                    'Payment Records',
                    Icons.payment,
                    Colors.orange,
                    () => Navigator.pushNamed(context, '/payment-records'),
                  ),
                  _buildMenuCard(
                    context,
                    'Sales Report',
                    Icons.bar_chart,
                    Colors.purple,
                    () => Navigator.pushNamed(context, '/sales-report'),
                  ),
                  _buildMenuCard(
                    context,
                    'Borrow Settlement',
                    Icons.account_balance_wallet,
                    Colors.red,
                    () => Navigator.pushNamed(context, '/borrow-settlement'),
                  ),
                  _buildMenuCard(
                    context,
                    'SMS Preview',
                    Icons.message,
                    Colors.teal,
                    () => Navigator.pushNamed(context, '/sms-preview'),
                  ),
                  _buildMenuCard(
                    context,
                    'Settings',
                    Icons.settings,
                    Colors.grey,
                    () => Navigator.pushNamed(context, '/settings'),
                  ),
                ],
              ),
            ),
          ),

          // Footer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
            color: Theme.of(
              context,
            ).primaryColor.withAlpha((0.1 * 255).round()),
            child: Text(
              'Made with 💗 by Manav Yaduvanshi',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: color),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
