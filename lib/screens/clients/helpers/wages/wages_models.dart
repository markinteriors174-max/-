class RosterWorker {
  final String id;
  final String name;
  final double dailyRate;

  RosterWorker({
    required this.id,
    required this.name,
    required this.dailyRate,
  });

  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'dailyRate': dailyRate};
  factory RosterWorker.fromMap(Map<String, dynamic> map) => RosterWorker(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: map['name'] ?? '',
        dailyRate: (map['dailyRate'] as num?)?.toDouble() ?? 1000.0,
      );
}

class SiteWageEntry {
  final String id;
  final String workerName;
  final int workerCount;
  final String attendanceType;
  final double daysWorked;
  final double wagePerWorker;
  final double advanceAmount;
  final double overtimeExtra;
  final String date;
  final String dayName;
  final String note;

  SiteWageEntry({
    required this.id,
    required this.workerName,
    required this.workerCount,
    this.attendanceType = 'Full',
    this.daysWorked = 1.0,
    required this.wagePerWorker,
    this.advanceAmount = 0.0,
    this.overtimeExtra = 0.0,
    required this.date,
    this.dayName = '',
    this.note = '',
  });

  double get grossWage => (wagePerWorker > 0) ? (wagePerWorker * workerCount) + overtimeExtra : (workerCount * daysWorked * wagePerWorker) + overtimeExtra;
  double get totalWage => grossWage;
  double get netPayable => (grossWage - advanceAmount) > 0 ? (grossWage - advanceAmount) : 0.0;

  SiteWageEntry copyWith({
    String? id,
    String? workerName,
    int? workerCount,
    String? attendanceType,
    double? daysWorked,
    double? wagePerWorker,
    double? advanceAmount,
    double? overtimeExtra,
    String? date,
    String? dayName,
    String? note,
  }) {
    return SiteWageEntry(
      id: id ?? this.id,
      workerName: workerName ?? this.workerName,
      workerCount: workerCount ?? this.workerCount,
      attendanceType: attendanceType ?? this.attendanceType,
      daysWorked: daysWorked ?? this.daysWorked,
      wagePerWorker: wagePerWorker ?? this.wagePerWorker,
      advanceAmount: advanceAmount ?? this.advanceAmount,
      overtimeExtra: overtimeExtra ?? this.overtimeExtra,
      date: date ?? this.date,
      dayName: dayName ?? this.dayName,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'workerName': workerName,
        'workerCount': workerCount,
        'attendanceType': attendanceType,
        'daysWorked': daysWorked,
        'wagePerWorker': wagePerWorker,
        'advanceAmount': advanceAmount,
        'overtimeExtra': overtimeExtra,
        'date': date,
        'dayName': dayName,
        'note': note,
      };

  factory SiteWageEntry.fromMap(Map<String, dynamic> map) => SiteWageEntry(
        id: map['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        workerName: map['workerName'] ?? 'Worker / Team',
        workerCount: (map['workerCount'] as num?)?.toInt() ?? 1,
        attendanceType: map['attendanceType'] ?? 'Full',
        daysWorked: (map['daysWorked'] as num?)?.toDouble() ?? 1.0,
        wagePerWorker: (map['wagePerWorker'] as num?)?.toDouble() ?? 0.0,
        advanceAmount: (map['advanceAmount'] as num?)?.toDouble() ?? 0.0,
        overtimeExtra: (map['overtimeExtra'] as num?)?.toDouble() ?? 0.0,
        date: map['date'] ?? '',
        dayName: map['dayName'] ?? '',
        note: map['note'] ?? '',
      );
}
