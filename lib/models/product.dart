class Product {
  final String name;
  final int quantity;
  final double rate;
  final double amount;

  Product({
    required this.name,
    required this.quantity,
    required this.rate,
  }) : amount = quantity * rate;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'rate': rate,
      'amount': amount,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      name: map['name'],
      quantity: map['quantity'],
      rate: map['rate'],
    );
  }
}
