class Customer {
  final String id;
  final String name;
  final String mobile;
  final double borrowBalance;

  Customer({
    required this.id,
    required this.name,
    required this.mobile,
    this.borrowBalance = 0.0,
  });

  Customer copyWith({
    String? id,
    String? name,
    String? mobile,
    double? borrowBalance,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      borrowBalance: borrowBalance ?? this.borrowBalance,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mobile': mobile,
      'borrowBalance': borrowBalance,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'],
      name: map['name'],
      mobile: map['mobile'],
      borrowBalance: map['borrowBalance'] ?? 0.0,
    );
  }
}
