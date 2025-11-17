import '../models/bill.dart';
import '../utils/format_utils.dart';

class ReportService {
  static Map<String, dynamic> generateDailyReport(List<Bill> bills, DateTime date) {
    List<Bill> dailyBills = bills.where((bill) {
      return bill.createdAt.year == date.year &&
             bill.createdAt.month == date.month &&
             bill.createdAt.day == date.day;
    }).toList();

    double totalSales = 0.0;
    double totalDiscount = 0.0;
    double cashPayments = 0.0;
    double onlinePayments = 0.0;
    double borrowPayments = 0.0;

    for (var bill in dailyBills) {
      totalSales += bill.totalAmount;
      totalDiscount += bill.discount;

      switch (bill.paymentMethod.toLowerCase()) {
        case 'cash':
          cashPayments += bill.finalAmount;
          break;
        case 'online':
          onlinePayments += bill.finalAmount;
          break;
        case 'borrow':
          borrowPayments += bill.finalAmount;
          break;
      }
    }

    return {
      'date': FormatUtils.formatDate(date),
      'totalBills': dailyBills.length,
      'totalSales': totalSales,
      'totalDiscount': totalDiscount,
      'netSales': totalSales - totalDiscount,
      'cashPayments': cashPayments,
      'onlinePayments': onlinePayments,
      'borrowPayments': borrowPayments,
      'bills': dailyBills,
    };
  }

  static Map<String, dynamic> generateWeeklyReport(List<Bill> bills, DateTime startDate) {
    DateTime endDate = startDate.add(const Duration(days: 6));

    List<Bill> weeklyBills = bills.where((bill) {
      return bill.createdAt.isAfter(startDate.subtract(const Duration(days: 1))) &&
             bill.createdAt.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();

    double totalSales = 0.0;
    double totalDiscount = 0.0;
    Map<String, double> paymentMethodTotals = {};

    for (var bill in weeklyBills) {
      totalSales += bill.totalAmount;
      totalDiscount += bill.discount;

      String method = bill.paymentMethod.toLowerCase();
      paymentMethodTotals[method] = (paymentMethodTotals[method] ?? 0) + bill.finalAmount;
    }

    return {
      'startDate': FormatUtils.formatDate(startDate),
      'endDate': FormatUtils.formatDate(endDate),
      'totalBills': weeklyBills.length,
      'totalSales': totalSales,
      'totalDiscount': totalDiscount,
      'netSales': totalSales - totalDiscount,
      'paymentMethodTotals': paymentMethodTotals,
      'bills': weeklyBills,
    };
  }

  static Map<String, dynamic> generateMonthlyReport(List<Bill> bills, int year, int month) {
    List<Bill> monthlyBills = bills.where((bill) {
      return bill.createdAt.year == year && bill.createdAt.month == month;
    }).toList();

    double totalSales = 0.0;
    double totalDiscount = 0.0;
    Map<String, double> dailySales = {};
    Map<String, double> paymentMethodTotals = {};

    for (var bill in monthlyBills) {
      totalSales += bill.totalAmount;
      totalDiscount += bill.discount;

      String dayKey = FormatUtils.formatDate(bill.createdAt);
      dailySales[dayKey] = (dailySales[dayKey] ?? 0) + bill.finalAmount;

      String method = bill.paymentMethod.toLowerCase();
      paymentMethodTotals[method] = (paymentMethodTotals[method] ?? 0) + bill.finalAmount;
    }

    return {
      'year': year,
      'month': month,
      'totalBills': monthlyBills.length,
      'totalSales': totalSales,
      'totalDiscount': totalDiscount,
      'netSales': totalSales - totalDiscount,
      'dailySales': dailySales,
      'paymentMethodTotals': paymentMethodTotals,
      'bills': monthlyBills,
    };
  }
}
