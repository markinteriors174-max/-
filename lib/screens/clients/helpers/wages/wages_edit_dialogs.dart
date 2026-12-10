import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import 'wages_models.dart';
import 'wages_pin_helper.dart';

class WagesEditDialogs {
  static Future<void> showEditAdvanceDialog({
    required BuildContext context,
    required RosterWorker worker,
    required double currentAdv,
    required Function(double newAdv) onSave,
  }) async {
    final advCtrl = TextEditingController(
      text: currentAdv > 0 ? (currentAdv % 1 == 0 ? currentAdv.toInt().toString() : currentAdv.toString()) : '',
    );
    final pinCtrl = TextEditingController();

    final bool? isUnlocked = await showDialog<bool>(
      context: context,
      builder: (pCtx) => AlertDialog(
        title: Text('EDIT ADVANCE FOR ${worker.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Total Advance: ₹${currentAdv.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
            const SizedBox(height: 10),
            TextField(
              controller: advCtrl,
              keyboardType: TextInputType.number,
              decoration: AppStyles.inputDecoration('Advance Amount ₹ (അഡ്വാൻസ് തുക)'),
            ),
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
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706)),
            onPressed: () {
              if (pinCtrl.text.trim() == WagesPinHelper.requiredPin) {
                Navigator.pop(pCtx, true);
              } else {
                ScaffoldMessenger.of(pCtx).showSnackBar(
                  const SnackBar(content: Text('❌ Incorrect Security PIN. Advance amount remains locked!'), backgroundColor: Colors.red),
                );
                Navigator.pop(pCtx, false);
              }
            },
            child: const Text('SAVE ADVANCE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (isUnlocked == true) {
      final newAdv = double.tryParse(advCtrl.text.trim()) ?? 0.0;
      onSave(newAdv);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✓ Advance ₹${newAdv.toStringAsFixed(0)} saved for ${worker.name}!'), backgroundColor: const Color(0xFF15803D)),
      );
    }
  }

  static Future<void> showEditRateDialog({
    required BuildContext context,
    required RosterWorker worker,
    required Function(double newRate) onSave,
  }) async {
    final formattedRate = worker.dailyRate % 1 == 0 ? worker.dailyRate.toInt().toString() : worker.dailyRate.toString();
    final newRateCtrl = TextEditingController(text: formattedRate);
    final pinCtrl = TextEditingController();

    final bool? isUnlocked = await showDialog<bool>(
      context: context,
      builder: (pCtx) => AlertDialog(
        title: Text('EDIT WAGE RATE FOR ${worker.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current Daily Rate: ₹$formattedRate', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: newRateCtrl,
              keyboardType: TextInputType.number,
              decoration: AppStyles.inputDecoration('New Daily Rate ₹ (പുതിയ കൂലി)'),
            ),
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
              if (pinCtrl.text.trim() == WagesPinHelper.requiredPin) {
                Navigator.pop(pCtx, true);
              } else {
                ScaffoldMessenger.of(pCtx).showSnackBar(
                  const SnackBar(content: Text('❌ Incorrect Security PIN. Wage rate remains locked!'), backgroundColor: Colors.red),
                );
                Navigator.pop(pCtx, false);
              }
            },
            child: const Text('SAVE RATE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (isUnlocked == true) {
      final newRate = double.tryParse(newRateCtrl.text.trim()) ?? worker.dailyRate;
      onSave(newRate);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✓ Wage rate updated to ₹${newRate.toStringAsFixed(0)} for ${worker.name}!'), backgroundColor: const Color(0xFF15803D)),
      );
    }
  }
}
