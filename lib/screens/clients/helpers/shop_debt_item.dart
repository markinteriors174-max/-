class ShopDebtItem {
  final String id;
  final String shopName;
  final double amount;
  final String date;

  ShopDebtItem({required this.id, required this.shopName, required this.amount, required this.date});

  Map<String, dynamic> toMap() => {'id': id, 'shop_name': shopName, 'amount': amount, 'date': date};

  factory ShopDebtItem.fromMap(Map<String, dynamic> map) => ShopDebtItem(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        shopName: map['shop_name'] ?? map['shopName'] ?? '',
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        date: map['date'] ?? '',
      );
}

class ShopPaymentItem {
  final String id;
  final double amount;
  final String date;

  ShopPaymentItem({required this.id, required this.amount, required this.date});

  Map<String, dynamic> toMap() => {'id': id, 'amount': amount, 'date': date};

  factory ShopPaymentItem.fromMap(Map<String, dynamic> map) => ShopPaymentItem(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        date: map['date'] ?? '',
      );
}

class ShopDebtSummaryData {
  final List<ShopDebtItem> items;
  final List<ShopPaymentItem> payments;
  final double vehicleCharge;
  final double totalBillAmount;

  ShopDebtSummaryData({
    required this.items,
    this.payments = const [],
    required this.vehicleCharge,
    this.totalBillAmount = 0.0,
  });

  double get totalShopDebts => items.isNotEmpty ? items.fold(0.0, (sum, i) => sum + i.amount) : totalBillAmount;
  double get totalPaid => payments.fold(0.0, (sum, p) => sum + p.amount);
}
