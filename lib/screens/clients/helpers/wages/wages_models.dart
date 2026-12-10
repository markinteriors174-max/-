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
  final String attendanceType; // 'Full' (1.0), 'Half' (0.5), 'Absent' (0.0)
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

  double get grossWage => (workerCount * daysWorked * wagePerWorker) + overtimeExtra;
  double get totalWage => grossWage;
  double get netPayable => (grossWage - advanceAmount) > 0 ? (grossWage - advanceAmount) : 0.0;

  String get attendanceDisplayLabel {
    if (attendanceType == 'Full' || daysWorked == 1.0) return '1.0 Full Day';
    if (attendanceType == 'Half' || daysWorked == 0.5) return '0.5 Half Day (അരപ്പണി)';
    if (daysWorked > 0) return '${daysWorked.toStringAsFixed(1)} Days (${daysWorked.toStringAsFixed(1)} പണി)';
    return '0.0 Leave / Absent';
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
