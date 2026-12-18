import 'package:flutter/material.dart';
import '../models/client_model.dart';
import '../services/site_folder_stream_service.dart';
import '../utils/calculator_utils.dart';

class PendingPaymentClientPicker {
  static void show(BuildContext context, {required double amount, required ValueChanged<String> onClientSelected}) {
    final clients = List<Client>.from(SiteFolderStreamService.instance.currentClients.where((c) => !c.isFinished));
    clients.sort((a, b) {
      final aBal = a.totalContractAmount - a.advanceReceived;
      final bBal = b.totalContractAmount - b.advanceReceived;
      final aDiff = (aBal - amount).abs();
      final bDiff = (bBal - amount).abs();
      return aDiff.compareTo(bDiff);
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.75,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('SELECT CLIENT FOR ₹${CalculatorUtils.formatIndianCurrency(amount)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: Color(0xFF0F172A))),
                IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const Text('Sorted by closest Balance Due match', style: TextStyle(fontSize: 10.5, color: Colors.black54)),
            const SizedBox(height: 10),
            Expanded(
              child: clients.isEmpty
                  ? const Center(child: Text('No active clients found.'))
                  : ListView.separated(
                      itemCount: clients.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, idx) {
                        final c = clients[idx];
                        final balance = (c.totalContractAmount - c.advanceReceived).clamp(0.0, double.infinity);
                        return ListTile(
                          dense: true,
                          title: Text('${c.clientName} (${c.unitNumber})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                          subtitle: Text('Location: ${c.siteLocation} • Balance: ₹${CalculatorUtils.formatIndianCurrency(balance)}', style: const TextStyle(fontSize: 10)),
                          trailing: const Icon(Icons.chevron_right, color: Color(0xFF2563EB)),
                          onTap: () {
                            Navigator.pop(ctx);
                            onClientSelected(c.unitNumber);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
