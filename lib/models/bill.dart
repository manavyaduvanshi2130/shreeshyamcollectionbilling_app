import 'product.dart';

class Bill {
  final String id;
  final String customerName;
  final String customerMobile;
  final List<Product> products;
  final double totalAmount;
  final double discount;
  final String paymentMethod;
  final DateTime createdAt;
  final double amountPaid;

  Bill({
    required this.id,
    required this.customerName,
    required this.customerMobile,
    required this.products,
    required this.totalAmount,
    required this.discount,
    required this.paymentMethod,
    required this.createdAt,
    this.amountPaid = 0.0,
  });

  double get finalAmount => totalAmount - discount;
  double get borrowedAmount => finalAmount - amountPaid;

  Bill copyWith({
    String? id,
    String? customerName,
    String? customerMobile,
    List<Product>? products,
    double? totalAmount,
    double? discount,
    String? paymentMethod,
    DateTime? createdAt,
    double? amountPaid,
  }) {
    return Bill(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerMobile: customerMobile ?? this.customerMobile,
      products: products ?? this.products,
      totalAmount: totalAmount ?? this.totalAmount,
      discount: discount ?? this.discount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
      amountPaid: amountPaid ?? this.amountPaid,
    );
  }
}
