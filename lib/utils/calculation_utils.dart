class CalculationUtils {
  static double calculateTotalAmount(List<Map<String, dynamic>> products) {
    double total = 0.0;
    for (var product in products) {
      total += product['quantity'] * product['rate'];
    }
    return total;
  }

  static double calculateDiscount(double totalAmount, double discountPercent) {
    return totalAmount * (discountPercent / 100);
  }

  static double calculateFinalAmount(double totalAmount, double discount) {
    return totalAmount - discount;
  }

  static double calculateBalance(double totalAmount, double paidAmount) {
    return totalAmount - paidAmount;
  }

  static double calculateBorrowBalance(double currentBalance, double newAmount, bool isPayment) {
    if (isPayment) {
      return currentBalance - newAmount;
    } else {
      return currentBalance + newAmount;
    }
  }

  static Map<String, dynamic> calculateProductAmount(String name, int quantity, double rate) {
    double amount = quantity * rate;
    return {
      'name': name,
      'quantity': quantity,
      'rate': rate,
      'amount': amount,
    };
  }
}
