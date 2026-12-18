class RentalDaysEntry {
  final String id;
  final String itemName;
  final double dailyRate;
  final DateTime startDate;
  final DateTime endDate;
  final bool excludeSundays;
  final int deductDays;
  final String phoneNumber;
  final String upiId;

  RentalDaysEntry({
    required this.id,
    required this.itemName,
    required this.dailyRate,
    required this.startDate,
    required this.endDate,
    this.excludeSundays = true,
    this.deductDays = 0,
    this.phoneNumber = '',
    this.upiId = '',
  });

  int get totalCalendarDays => endDate.difference(startDate).inDays + 1;

  int get sundaysCount {
    if (!excludeSundays) return 0;
    int sundays = 0;
    DateTime current = DateTime(startDate.year, startDate.month, startDate.day);
    final last = DateTime(endDate.year, endDate.month, endDate.day);
    while (!current.isAfter(last)) {
      if (current.weekday == DateTime.sunday) sundays++;
      current = current.add(const Duration(days: 1));
    }
    return sundays;
  }

  int get netDays {
    final calc = totalCalendarDays - sundaysCount - deductDays;
    return calc < 0 ? 0 : calc;
  }

  double get netAmount => netDays * dailyRate;

  Map<String, dynamic> toMap() => {
        'id': id,
        'itemName': itemName,
        'dailyRate': dailyRate,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'excludeSundays': excludeSundays,
        'deductDays': deductDays,
        'phoneNumber': phoneNumber,
        'upiId': upiId,
      };

  factory RentalDaysEntry.fromMap(Map<String, dynamic> map) => RentalDaysEntry(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        itemName: map['itemName'] ?? 'Scaffolding / Equipment',
        dailyRate: (map['dailyRate'] as num?)?.toDouble() ?? 0.0,
        startDate: DateTime.tryParse(map['startDate'] ?? '') ?? DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.tryParse(map['endDate'] ?? '') ?? DateTime.now(),
        excludeSundays: map['excludeSundays'] as bool? ?? true,
        deductDays: (map['deductDays'] as num?)?.toInt() ?? 0,
        phoneNumber: map['phoneNumber'] ?? map['phone'] ?? '',
        upiId: map['upiId'] ?? map['upi'] ?? '',
      );
}
