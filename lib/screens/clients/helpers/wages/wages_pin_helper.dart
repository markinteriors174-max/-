import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';

class WagesPinHelper {
  static const String requiredPin = '1234';

  static Future<bool> promptPin1234(
    BuildContext context, {
    required String title,
    String subtitle = 'Enter Security PIN to authorize edit',
  }) async {
    final pinCtrl = TextEditingController();
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (pCtx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.black87)),
            const SizedBox(height: 10),
            TextField(
              controller: pinCtrl,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              decoration: AppStyles.inputDecoration('SECURITY PIN'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(pCtx, false), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF15803D)),
            onPressed: () {
              if (pinCtrl.text.trim() == requiredPin) {
                Navigator.pop(pCtx, true);
              } else {
                ScaffoldMessenger.of(pCtx).showSnackBar(
                  const SnackBar(content: Text('❌ Incorrect Security PIN. Action locked!'), backgroundColor: Colors.red),
                );
                Navigator.pop(pCtx, false);
              }
            },
            child: const Text('VERIFY & PROCEED', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    return result == true;
  }
}
