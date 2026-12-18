class PendingPaymentMatch {
  final String id;
  final double amount;
  final String senderName;
  final String? matchedClientId;
  final String? matchedClientName;
  final String? matchedClientUnit;
  final double matchedClientBalance;
  final String rawText;
  final DateTime timestamp;
  final String status;
  final String? txnId;
  final String? bankSource;

  PendingPaymentMatch({
    required this.id,
    required this.amount,
    required this.senderName,
    this.matchedClientId,
    this.matchedClientName,
    this.matchedClientUnit,
    this.matchedClientBalance = 0.0,
    required this.rawText,
    required this.timestamp,
    this.status = 'pending',
    this.txnId,
    this.bankSource,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'amount': amount,
        'senderName': senderName,
        'matchedClientId': matchedClientId,
        'matchedClientName': matchedClientName,
        'matchedClientUnit': matchedClientUnit,
        'matchedClientBalance': matchedClientBalance,
        'rawText': rawText,
        'timestamp': timestamp.toIso8601String(),
        'status': status,
        'txnId': txnId,
        'bankSource': bankSource,
      };

  factory PendingPaymentMatch.fromMap(Map<String, dynamic> map) => PendingPaymentMatch(
        id: map['id']?.toString() ?? '',
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        senderName: map['senderName']?.toString() ?? '',
        matchedClientId: map['matchedClientId']?.toString(),
        matchedClientName: map['matchedClientName']?.toString(),
        matchedClientUnit: map['matchedClientUnit']?.toString(),
        matchedClientBalance: (map['matchedClientBalance'] as num?)?.toDouble() ?? 0.0,
        rawText: map['rawText']?.toString() ?? '',
        timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? '') ?? DateTime.now(),
        status: map['status']?.toString() ?? 'pending',
        txnId: map['txnId']?.toString(),
        bankSource: map['bankSource']?.toString(),
      );
}
