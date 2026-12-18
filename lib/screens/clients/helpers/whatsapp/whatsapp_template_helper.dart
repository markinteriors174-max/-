import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../models/client_model.dart';
import '../../../../utils/calculator_utils.dart';

class WhatsappTemplateHelper {
  static String formatPhone(String phone) {
    String clean = phone.replaceAll(RegExp(r'\D'), '');
    if (clean.length == 10) clean = '91$clean';
    return clean;
  }

  static String buildScheduleMessage(Client client, {String? startDate, String? sheetDate, String? finishDate}) {
    final unit = client.unitNumber.toUpperCase();
    final name = client.clientName;
    final sDate = startDate ?? 'Scheduled';
    final shDate = sheetDate ?? 'Pending';
    final fDate = finishDate ?? 'Pending';

    return ' *PCM WAYANAD - SITE SCHEDULE UPDATE*\n\n'
        ' Client: *$name* ($unit)\n'
        ' Location: ${client.siteLocation}\n\n'
        ' Start Date: $sDate\n'
        ' Sheet Fitting Date: $shDate\n'
        ' Work Finishing Date: $fDate\n\n'
        'Thank you for choosing Premium Ceiling Masters, Wayanad!';
  }

  static String buildPaymentReminderMessage(Client client, {double extraWorkTotal = 0.0}) {
    final unit = client.unitNumber.toUpperCase();
    final name = client.clientName;
    final effTotal = client.totalContractAmount + extraWorkTotal;
    final effBalance = client.balanceDue + extraWorkTotal;
    final totalFmt = CalculatorUtils.formatIndianCurrency(effTotal);
    final paidFmt = CalculatorUtils.formatIndianCurrency(client.advanceReceived);
    final balFmt = CalculatorUtils.formatIndianCurrency(effBalance);

    return ' *PCM WAYANAD - PAYMENT SUMMARY & REMINDER*\n\n'
        ' Client: *$name* ($unit)\n'
        ' Total Contract Value: ₹$totalFmt\n'
        ' Total Received / Paid: ₹$paidFmt\n'
        ' *Balance Due: ₹$balFmt*\n\n'
        'Kindly process the due payment at your earliest convenience. Thank you!';
  }

  static String buildSiteUpdateMessage(Client client, String customNote) {
    final unit = client.unitNumber.toUpperCase();
    final name = client.clientName;

    return ' *PCM WAYANAD - SITE WORK UPDATE*\n\n'
        ' Client: *$name* ($unit)\n'
        ' Location: ${client.siteLocation}\n\n'
        ' Update: $customNote\n\n'
        'Contact PCM Wayanad for any queries.';
  }

  static Future<void> launchWhatsApp(BuildContext context, String phone, String message) async {
    final cleanPhone = formatPhone(phone);
    final encodedMsg = Uri.encodeComponent(message);
    final url = Uri.parse('https://wa.me/$cleanPhone?text=$encodedMsg');

    final messenger = ScaffoldMessenger.of(context);
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await Clipboard.setData(ClipboardData(text: message));
        messenger.showSnackBar(const SnackBar(content: Text('WhatsApp unavailable. Message copied to clipboard!')));
      }
    } catch (e) {
      await Clipboard.setData(ClipboardData(text: message));
      messenger.showSnackBar(const SnackBar(content: Text('Message copied to clipboard!')));
    }
  }
}
