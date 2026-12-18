import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../services/upi_payment_launcher.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import 'site_internal_share_service.dart';

class WorkerCompanyShareDialog {
  static Future<void> show(BuildContext context, Client client) async {
    List<SiteWorkerShare> items = await SiteInternalShareService.loadWorkerShares(client);
    if (!context.mounted) return;
    final nameCtrl = TextEditingController(), pctCtrl = TextEditingController(), amtCtrl = TextEditingController(), notesCtrl = TextEditingController();
    bool isPaid = false;
    String? editingId, errorText;

    void clearForm() {
      editingId = null; errorText = null; isPaid = false;
      nameCtrl.clear(); pctCtrl.clear(); amtCtrl.clear(); notesCtrl.clear();
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final siteTotal = client.totalContractAmount;
          return AlertDialog(
            title: const Text('WORKER SITE SHARE (Company Share)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.border)),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 380,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Premium Ceiling Masters • ${client.unitNumber} (₹${CalculatorUtils.formatIndianCurrency(siteTotal)})', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.black54)),
                  const SizedBox(height: 8),
                  if (items.isNotEmpty) ...[
                    ...items.map((e) => Card(
                      margin: const EdgeInsets.only(bottom: 6),
                      color: const Color(0xFFF8FAFC),
                      child: ListTile(
                        dense: true,
                        title: Text(e.workerName, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                        subtitle: Text('${e.percentage.toStringAsFixed(1)}% • ₹${CalculatorUtils.formatIndianCurrency(e.amount)}${e.notes.isNotEmpty ? ' • ${e.notes}' : ''}', style: const TextStyle(fontSize: 10.5)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          InkWell(
                            onTap: () => UpiPaymentLauncher.launchGPay(context: context, name: e.workerName, phone: '', amount: e.amount),
                            child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF15803D), borderRadius: BorderRadius.circular(4)), child: const Text('GPay', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900))),
                          ),
                          const SizedBox(width: 4),
                          InkWell(
                            onTap: () async {
                              items = items.map((x) => x.id == e.id ? x.copyWith(isPaid: !x.isPaid) : x).toList();
                              await SiteInternalShareService.saveWorkerShares(client, items);
                              setS(() {});
                            },
                            child: Icon(e.isPaid ? Icons.check_circle : Icons.pending_actions, size: 18, color: e.isPaid ? const Color(0xFF0F766E) : const Color(0xFFEA580C)),
                          ),
                          IconButton(icon: const Icon(Icons.edit, size: 16), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () {
                            setS(() {
                              editingId = e.id; nameCtrl.text = e.workerName; notesCtrl.text = e.notes;
                              pctCtrl.text = e.percentage > 0 ? e.percentage.toStringAsFixed(1) : '';
                              amtCtrl.text = e.amount > 0 ? e.amount.toStringAsFixed(0) : '';
                              isPaid = e.isPaid; errorText = null;
                            });
                          }),
                          IconButton(icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () async {
                            items = items.where((x) => x.id != e.id).toList();
                            await SiteInternalShareService.saveWorkerShares(client, items);
                            setS(() {});
                          }),
                        ]),
                      ),
                    )),
                    const Divider(height: 12),
                  ],
                  TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Worker Name (വർക്കറുടെ പേര്) *', errorText: errorText, isDense: true, border: const OutlineInputBorder())),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: TextField(controller: pctCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) { final p = double.tryParse(v.trim()) ?? 0; if (siteTotal > 0 && p >= 0) amtCtrl.text = (siteTotal * p / 100).toStringAsFixed(0); setS(() {}); }, decoration: const InputDecoration(labelText: 'Company Share %', suffixText: '%', isDense: true, border: OutlineInputBorder()))),
                    const SizedBox(width: 8),
                    Expanded(child: TextField(controller: amtCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (v) { final a = double.tryParse(v.trim()) ?? 0; if (siteTotal > 0 && a >= 0) pctCtrl.text = ((a / siteTotal) * 100).toStringAsFixed(1); setS(() {}); }, decoration: const InputDecoration(labelText: 'Paid to Company (₹)', prefixText: '₹ ', isDense: true, border: OutlineInputBorder()))),
                  ]),
                  const SizedBox(height: 8),
                  TextField(controller: notesCtrl, decoration: const InputDecoration(labelText: 'Notes (Optional)', isDense: true, border: OutlineInputBorder())),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero, value: isPaid, activeTrackColor: const Color(0xFF0F766E),
                    onChanged: (v) => setS(() => isPaid = v),
                    title: Text(isPaid ? 'Received by Company (ലഭിച്ചു ✓)' : 'Pending (ലഭിക്കാനുണ്ട്)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: isPaid ? const Color(0xFF166534) : const Color(0xFFC2410C))),
                  ),
                ]),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F766E), foregroundColor: Colors.white),
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty) { setS(() => errorText = 'Worker Name (പേര്) നിർബന്ധമാണ്'); return; }
                  final entry = SiteWorkerShare(
                    id: editingId ?? 'ws_${DateTime.now().microsecondsSinceEpoch}',
                    workerName: nameCtrl.text.trim(), notes: notesCtrl.text.trim(),
                    percentage: double.tryParse(pctCtrl.text.trim()) ?? 0, amount: double.tryParse(amtCtrl.text.trim()) ?? 0,
                    isPaid: isPaid, updatedAt: DateTime.now().toIso8601String(),
                  );
                  items = editingId == null ? [entry, ...items] : items.map((x) => x.id == editingId ? entry : x).toList();
                  await SiteInternalShareService.saveWorkerShares(client, items);
                  setS(clearForm);
                },
                child: Text(editingId == null ? 'Save & Add Another' : 'Update'),
              ),
            ],
          );
        },
      ),
    );
  }
}
