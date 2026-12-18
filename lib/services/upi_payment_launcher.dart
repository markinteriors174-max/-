import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/calculator_utils.dart';

class UpiPaymentLauncher {
  static Future<void> makePhoneCall(BuildContext context, String rawPhone) async {
    final cleanDigits = rawPhone.replaceAll(RegExp(r'[^\d+]'), '').trim();
    if (cleanDigits.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Valid phone number required for calling.'), backgroundColor: Colors.orange),
        );
      }
      return;
    }
    final url = Uri.parse('tel:$cleanDigits');
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        await launchUrl(url, mode: LaunchMode.externalNonBrowserApplication);
      }
    } catch (e) {
      debugPrint('Call launch notice: $e');
    }
  }

  static Future<void> launchGPay({
    required BuildContext context,
    required String name,
    required String phone,
    String? upiId,
    required double amount,
  }) async {
    final String cleanPhone = phone.replaceAll(RegExp(r'\D'), '').trim();
    final String targetUpi = (upiId != null && upiId.trim().isNotEmpty)
        ? upiId.trim()
        : (cleanPhone.isNotEmpty ? '$cleanPhone@upi' : '');
    final String fmtAmt = amount > 0 ? amount.toStringAsFixed(2) : '0.00';
    final String encName = Uri.encodeComponent(name.isNotEmpty ? name : 'PCM Vendor');

    bool launched = false;

    if (targetUpi.isNotEmpty && targetUpi.contains('@')) {
      final gpayUri = Uri.parse('tez://upi/pay?pa=$targetUpi&pn=$encName&am=$fmtAmt&cu=INR');
      final genericUpiUri = Uri.parse('upi://pay?pa=$targetUpi&pn=$encName&am=$fmtAmt&cu=INR');

      try {
        if (await canLaunchUrl(gpayUri)) {
          await launchUrl(gpayUri, mode: LaunchMode.externalApplication);
          launched = true;
        } else if (await canLaunchUrl(genericUpiUri)) {
          await launchUrl(genericUpiUri, mode: LaunchMode.externalApplication);
          launched = true;
        }
      } catch (_) {}
    }

    final String copyText = cleanPhone.isNotEmpty ? '$cleanPhone (₹${CalculatorUtils.formatIndianCurrency(amount)})' : '₹${CalculatorUtils.formatIndianCurrency(amount)}';
    await Clipboard.setData(ClipboardData(text: cleanPhone.isNotEmpty ? cleanPhone : fmtAmt));

    if (context.mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✓ GPay-ലേക്ക് നമ്പറും തുകയും കോപ്പി ചെയ്തു: $copyText'),
          backgroundColor: const Color(0xFF15803D),
          duration: const Duration(seconds: 4),
        ),
      );
    }

    if (!launched) {
      final fallbackGpay = Uri.parse('tez://upi/pay');
      try {
        if (await canLaunchUrl(fallbackGpay)) {
          await launchUrl(fallbackGpay, mode: LaunchMode.externalApplication);
        }
      } catch (_) {}
    }
  }
}
