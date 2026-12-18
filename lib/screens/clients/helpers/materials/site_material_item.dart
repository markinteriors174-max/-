class SiteMaterialItem {
  final String id;
  final String name;
  final double orderedQty;
  final double deliveredQty;
  final double returnedQty;
  final String unit;
  final String date;

  SiteMaterialItem({
    required this.id,
    required this.name,
    required this.orderedQty,
    required this.deliveredQty,
    double? returnedQty,
    required this.unit,
    required this.date,
  }) : returnedQty = returnedQty ?? ((orderedQty - deliveredQty) > 0 ? (orderedQty - deliveredQty) : 0.0);

  double get remainingQty => (orderedQty - deliveredQty - returnedQty).clamp(0.0, double.infinity);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'orderedQty': orderedQty,
        'deliveredQty': deliveredQty,
        'returnedQty': returnedQty,
        'unit': unit,
        'date': date,
      };

  factory SiteMaterialItem.fromMap(Map<String, dynamic> map) => SiteMaterialItem(
        id: map['id']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        orderedQty: (map['orderedQty'] ?? 0.0).toDouble(),
        deliveredQty: (map['deliveredQty'] ?? 0.0).toDouble(),
        returnedQty: (map['returnedQty'] ?? 0.0).toDouble(),
        unit: map['unit']?.toString() ?? 'Nos',
        date: map['date']?.toString() ?? '',
      );
}
