class SiteMaterialItem {
  final String id;
  final String name;
  final double orderedQty;
  final double deliveredQty;
  final double returnedQty;
  final String unit;
  final double unitPrice;
  final String date;

  SiteMaterialItem({
    required this.id,
    required this.name,
    required this.orderedQty,
    required this.deliveredQty,
    double? returnedQty,
    required this.unit,
    this.unitPrice = 0.0,
    required this.date,
  }) : returnedQty = returnedQty ?? ((orderedQty - deliveredQty) > 0 ? (orderedQty - deliveredQty) : 0.0);

  double get remainingQty => (orderedQty - deliveredQty - returnedQty).clamp(0.0, double.infinity);
  double get netUsedQty => deliveredQty > 0 ? (deliveredQty - returnedQty).clamp(0.0, double.infinity) : orderedQty;
  double get totalCost => unitPrice > 0 ? (netUsedQty * unitPrice) : 0.0;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'orderedQty': orderedQty,
        'deliveredQty': deliveredQty,
        'returnedQty': returnedQty,
        'unit': unit,
        'unitPrice': unitPrice,
        'totalCost': totalCost,
        'date': date,
      };

  factory SiteMaterialItem.fromMap(Map<String, dynamic> map) => SiteMaterialItem(
        id: map['id']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        orderedQty: (map['orderedQty'] ?? 0.0).toDouble(),
        deliveredQty: (map['deliveredQty'] ?? 0.0).toDouble(),
        returnedQty: (map['returnedQty'] ?? 0.0).toDouble(),
        unit: map['unit']?.toString() ?? 'Nos',
        unitPrice: (map['unitPrice'] ?? map['unit_price'] ?? map['rate'] ?? 0.0).toDouble(),
        date: map['date']?.toString() ?? '',
      );
}
