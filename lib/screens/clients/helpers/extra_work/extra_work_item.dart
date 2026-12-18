class ExtraWorkItem {
  final String id;
  final String description;
  final double amount;
  final String date;
  final bool isApproved;

  ExtraWorkItem({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    this.isApproved = true,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'description': description,
        'amount': amount,
        'date': date,
        'isApproved': isApproved,
      };

  factory ExtraWorkItem.fromMap(Map<String, dynamic> map) => ExtraWorkItem(
        id: map['id']?.toString() ?? '',
        description: map['description']?.toString() ?? '',
        amount: (map['amount'] ?? 0.0).toDouble(),
        date: map['date']?.toString() ?? '',
        isApproved: map['isApproved'] as bool? ?? true,
      );
}
