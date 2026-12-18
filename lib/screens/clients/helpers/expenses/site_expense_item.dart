class SiteExpenseItem {
  final String id;
  final String description;
  final double amount;
  final String date;
  final String phoneNumber;
  final String upiId;

  SiteExpenseItem({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    this.phoneNumber = '',
    this.upiId = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'description': description,
        'amount': amount,
        'date': date,
        'phoneNumber': phoneNumber,
        'upiId': upiId,
      };

  factory SiteExpenseItem.fromMap(Map<String, dynamic> map) => SiteExpenseItem(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        description: map['description'] ?? '',
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        date: map['date'] ?? '',
        phoneNumber: map['phoneNumber'] ?? map['phone'] ?? '',
        upiId: map['upiId'] ?? map['upi'] ?? '',
      );
}
