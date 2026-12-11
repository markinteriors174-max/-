class SubmittedClientProfile {
  final String id, uid, unitNumber, name, phone, location, siteLocation, photoSource, status, updatedAtIso;
  final double totalAmount, discount, advancePaid;
  final List<String> appliedTiers;

  const SubmittedClientProfile({
    required this.id,
    this.uid = '',
    this.unitNumber = '',
    required this.name,
    required this.phone,
    required this.location,
    this.siteLocation = '',
    this.photoSource = '',
    this.status = 'Pending',
    this.totalAmount = 0,
    this.discount = 0,
    this.advancePaid = 0,
    this.appliedTiers = const [],
    this.updatedAtIso = '',
  });

  String get maskedPhone {
    final d = phone.replaceAll(RegExp(r'\D'), '');
    return d.length <= 4 ? (d.isEmpty ? 'Not provided' : '••••') : '${'•' * (d.length - 4)}${d.substring(d.length - 4)}';
  }

  double get netTotal => (totalAmount - discount).clamp(0, double.infinity);
  double get balanceDue => (netTotal - advancePaid).clamp(0, double.infinity);
  bool get isPaymentCleared => balanceDue <= 0;

  Map<String, dynamic> toJson() => {
        'id': id, 'uid': uid, 'unitNumber': unitNumber, 'name': name, 'phone': phone,
        'location': location, 'photoSource': photoSource, 'status': status,
        'totalAmount': totalAmount, 'discount': discount, 'advancePaid': advancePaid,
        'appliedTiers': appliedTiers, 'updatedAtIso': updatedAtIso,
      };

  factory SubmittedClientProfile.fromJson(Map<String, dynamic> m) => SubmittedClientProfile(
        id: (m['id'] ?? '').toString(), uid: (m['uid'] ?? '').toString(),
        unitNumber: (m['unitNumber'] ?? '').toString(), name: (m['name'] ?? '').toString(),
        phone: (m['phone'] ?? '').toString(), location: (m['location'] ?? '').toString(),
        photoSource: (m['photoSource'] ?? '').toString(), status: (m['status'] ?? 'Pending').toString(),
        totalAmount: (m['totalAmount'] as num?)?.toDouble() ?? 0.0,
        discount: (m['discount'] as num?)?.toDouble() ?? 0.0,
        advancePaid: (m['advancePaid'] as num?)?.toDouble() ?? 0.0,
        appliedTiers: (m['appliedTiers'] as List?)?.map((e) => e.toString()).toList() ?? const [],
        updatedAtIso: (m['updatedAtIso'] ?? '').toString(),
      );
}
