import 'notification_debug_log_service.dart';

class ParsedPaymentEvent {
  final double amount;
  final String senderName;
  final String packageName;
  final String rawText;
  final DateTime timestamp;
  final String? txnId;
  final String? bankSource;

  ParsedPaymentEvent({
    required this.amount,
    required this.senderName,
    required this.packageName,
    required this.rawText,
    required this.timestamp,
    this.txnId,
    this.bankSource,
  });
}

class PaymentNotificationParser {
  static const List<String> debitKeywords = [
    'debited', 'debit', 'you paid', 'paid to', 'sent to', 'transferred to', 'spent', 'withdrawn', 'purchase'
  ];

  static const List<String> creditKeywords = [
    'paid you', 'received', 'credited', 'credit', 'sent you', 'transferred from', 'deposited', 'added', 'is credited with', 'credited with'
  ];

  static ParsedPaymentEvent? parse({
    required String? packageName,
    required String? title,
    required String? text,
  }) {
    final fullText = '${title ?? ''} ${text ?? ''}'.trim();
    if (fullText.isEmpty) return null;
    final lowerText = fullText.toLowerCase();

    // 1. Debit Filter Check
    if (debitKeywords.any((k) => lowerText.contains(k))) {
      NotificationDebugLogService.instance.log(title: title ?? '', text: fullText, packageName: packageName ?? '', status: 'Skipped: Debit Keyword');
      return null;
    }

    // 2. Credit Match Check
    final isCredit = creditKeywords.any((k) => lowerText.contains(k));
    if (!isCredit) {
      NotificationDebugLogService.instance.log(title: title ?? '', text: fullText, packageName: packageName ?? '', status: 'Skipped: Not Credit');
      return null;
    }

    // 3. Amount Extraction (₹, Rs., Rs, INR)
    final amountMatch = RegExp(r'(?:₹|Rs\.?|INR)\s*([\d,]+(?:\.\d{1,2})?)', caseSensitive: false).firstMatch(fullText) ??
        RegExp(r'([\d,]+(?:\.\d{1,2})?)\s*(?:credited|received|paid|deposited)', caseSensitive: false).firstMatch(fullText);
    if (amountMatch == null) {
      NotificationDebugLogService.instance.log(title: title ?? '', text: fullText, packageName: packageName ?? '', status: 'Skipped: Amount Not Found');
      return null;
    }

    final String rawAmt = amountMatch.group(1)!.replaceAll(',', '');
    final double amount = double.tryParse(rawAmt) ?? 0.0;
    if (amount <= 0) return null;

    // 4. Txn ID & Bank Source Extraction
    String? txnId;
    final txnMatch = RegExp(r'(?:Txn\s*ID|Ref|Reference|Txn|Transaction)[:\s]+([A-Za-z0-9]{6,30})', caseSensitive: false).firstMatch(fullText);
    if (txnMatch != null) txnId = txnMatch.group(1);

    String? bankSource;
    if (title != null && title.trim().isNotEmpty && title.toLowerCase().contains('bank')) {
      bankSource = title.trim();
    } else {
      final bankMatch = RegExp(r'([A-Za-z\s]+Bank)', caseSensitive: false).firstMatch(fullText);
      if (bankMatch != null) bankSource = bankMatch.group(1)!.trim();
    }

    // 5. Sender Name Extraction
    String senderName = '';
    final gpayPaidYouMatch = RegExp(r'([A-Za-z\s]{2,30})\s+paid\s+you', caseSensitive: false).firstMatch(fullText);
    if (gpayPaidYouMatch != null) {
      senderName = gpayPaidYouMatch.group(1)!.trim();
    } else {
      final nameMatch = RegExp(r'(?:from|by|paid you|sent you)\s+([A-Za-z\s]{2,30})', caseSensitive: false).firstMatch(fullText);
      if (nameMatch != null) {
        final candidate = nameMatch.group(1)!.trim();
        final lowerCand = candidate.toLowerCase();
        if (!lowerCand.contains('bank') && !lowerCand.contains('account') && !lowerCand.contains('a/c') && lowerCand != 'c is' && lowerCand != 'is' && lowerCand != 'was') {
          senderName = candidate;
        }
      } else if (title != null && title.trim().isNotEmpty && !title.toLowerCase().contains('gpay') && !title.toLowerCase().contains('payment') && !title.toLowerCase().contains('bank')) {
        senderName = title.trim();
      }
    }

    if (senderName.isEmpty) {
      senderName = 'Unknown Bank Credit';
    }

    NotificationDebugLogService.instance.log(
      title: title ?? '',
      text: fullText,
      packageName: packageName ?? '',
      status: 'MATCHED: Sender="$senderName", Amount=₹$amount',
    );

    return ParsedPaymentEvent(
      amount: amount,
      senderName: senderName,
      packageName: packageName ?? '',
      rawText: fullText,
      timestamp: DateTime.now(),
      txnId: txnId,
      bankSource: bankSource,
    );
  }
}
