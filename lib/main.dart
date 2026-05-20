import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/add_bill_screen.dart';
import 'screens/bill_history_screen.dart';
import 'screens/payment_records_screen.dart';
import 'screens/sales_report_screen.dart';
import 'screens/borrow_settlement_screen.dart';
import 'screens/sms_preview_screen.dart';
import 'screens/settings_screen.dart';
import 'constants/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConstants.loadSettings();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BillShare',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true, elevation: 2),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const LoginScreen(),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/add-bill': (context) => const AddBillScreen(),
        '/bill-history': (context) => const BillHistoryScreen(),
        '/payment-records': (context) => const PaymentRecordsScreen(),
        '/sales-report': (context) => const SalesReportScreen(),
        '/borrow-settlement': (context) => const BorrowSettlementScreen(),
        '/sms-preview': (context) => const SmsPreviewScreen(),
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
