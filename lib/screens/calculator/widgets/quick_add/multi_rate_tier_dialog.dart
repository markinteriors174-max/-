import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../../../models/rate_tier.dart';

class MultiRateTierDialog {
  static void showAddTierDialog(BuildContext context, void Function(String name, double rate, String channel, String board) onAddTier) {
    final nameCtrl = TextEditingController();
    final rateCtrl = TextEditingController(text: '130');
    String selectedChannel = RateTierConstants.availableChannels.first;
    String selectedBoard = RateTierConstants.availableBoards.first;
    final customChannelCtrl = TextEditingController();
    final customBoardCtrl = TextEditingController();
    bool isCustomChannel = false;
    bool isCustomBoard = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.add_circle, color: Color(0xFFD97706)),
              SizedBox(width: 8),
              Text('Add New Rate Tier', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Tier Name (e.g. Executive)', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                TextField(controller: rateCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Rate (₹ / Sq.Ft)', prefixText: '₹ ', border: OutlineInputBorder(), isDense: true)),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedChannel,
                  decoration: const InputDecoration(labelText: 'Channel Selection', border: OutlineInputBorder(), isDense: true),
                  items: RateTierConstants.availableChannels.map((c) => DropdownMenuItem(value: c, child: Text(c == 'More' ? '➕ Custom Channel' : c, style: TextStyle(fontSize: 11, fontWeight: c == 'More' ? FontWeight.bold : FontWeight.normal)))).toList(),
                  onChanged: (val) { if (val != null) setDialogState(() { selectedChannel = val; isCustomChannel = (val == 'More'); }); },
                ),
                if (isCustomChannel) ...[const SizedBox(height: 6), TextField(controller: customChannelCtrl, decoration: const InputDecoration(labelText: 'Custom Channel Name', border: OutlineInputBorder(), isDense: true))],
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: selectedBoard,
                  decoration: const InputDecoration(labelText: 'Board Selection', border: OutlineInputBorder(), isDense: true),
                  items: RateTierConstants.availableBoards.map((b) => DropdownMenuItem(value: b, child: Text(b == 'More' ? '➕ Custom Board' : b, style: TextStyle(fontSize: 11, fontWeight: b == 'More' ? FontWeight.bold : FontWeight.normal)))).toList(),
                  onChanged: (val) { if (val != null) setDialogState(() { selectedBoard = val; isCustomBoard = (val == 'More'); }); },
                ),
                if (isCustomBoard) ...[const SizedBox(height: 6), TextField(controller: customBoardCtrl, decoration: const InputDecoration(labelText: 'Custom Board Name', border: OutlineInputBorder(), isDense: true))],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryButton, foregroundColor: Colors.white),
              onPressed: () {
                final name = nameCtrl.text.trim();
                final rate = double.tryParse(rateCtrl.text.trim()) ?? 0.0;
                final channel = isCustomChannel ? customChannelCtrl.text.trim() : selectedChannel;
                final board = isCustomBoard ? customBoardCtrl.text.trim() : selectedBoard;
                if (name.isNotEmpty && rate > 0) {
                  onAddTier(name, rate, channel.isNotEmpty ? channel : 'Standard G.I. (0.45mm)', board.isNotEmpty ? board : 'Gyproc (Saint-Gobain)');
                  Navigator.pop(ctx);
                }
              },
              child: const Text('ADD TIER'),
            ),
          ],
        ),
      ),
    );
  }
}
