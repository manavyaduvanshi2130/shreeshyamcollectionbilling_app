class Payment {
  final String id;
  final String customerId;
  final String? billId;
  final double amount;
  final DateTime date;
  final String type; // e.g., 'settlement'

  Payment({
    required this.id,
    required this.customerId,
    this.billId,
    required this.amount,
    required this.date,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'billId': billId,
      'amount': amount,
      'date': date.toIso8601String(),
      'type': type,
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'],
      customerId: map['customerId'],
      billId: map['billId'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      type: map['type'],
    );
  }
}
