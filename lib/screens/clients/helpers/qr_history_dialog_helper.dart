import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/client_model.dart';
import '../../../models/quotation.dart';
import '../../../theme/app_theme.dart';
import '../../../services/database_service.dart';
import '../../../services/customer_sync_service.dart';
import '../../../utils/calculator_utils.dart';
import '../../calculator/helpers/quotation_version_helper.dart';

class QrHistoryDialogHelper {
  static void showHistoryDialog(
    BuildContext context,
    Client client,
    Quotation? activeQuotation,
    Function(Quotation) onLoadQuotation,
    VoidCallback onRefresh,
  ) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator(color: Colors.white)),
    );

    List<Quotation> versions = [];
    try {
      versions = await QuotationVersionHelper.getVersionsForClient(
        client.phoneNumber,
        client.clientName,
        unitNumber: client.unitNumber,
      );
    } catch (_) {}

    // Auto-save/synthesize first snapshot if no versions found yet
    if (versions.isEmpty) {
      Quotation? fallback = activeQuotation ??
          await DatabaseService.instance.getQuotationByProjectIdOrUnit(client.unitNumber) ??
          await CustomerSyncService.instance.getQuotationFromCloud(client.unitNumber);

      if (fallback == null) {
        fallback = Quotation(
          unitNumber: client.unitNumber.isNotEmpty ? client.unitNumber : '# PCM-DRAFT',
          clientName: client.clientName,
          clientPhone: client.phoneNumber,
          clientLocation: client.siteLocation,
          date: DateFormat('dd-MM-yyyy hh:mm a').format(DateTime.now()),
          totalAmount: client.totalContractAmount,
          paidAmount: client.advanceReceived,
          balanceAmount: client.balanceDue,
          manualAmount: client.totalContractAmount,
          items: const [],
        );
      }

      try {
        final id = await DatabaseService.instance.saveFullQuotation(fallback);
        final saved = fallback.copyWith(id: id);
        versions.add(saved);
        CustomerSyncService.instance.saveQuotationToCloud(saved).catchError((_) {});
      } catch (_) {
        versions.add(fallback);
      }
    }

    if (context.mounted) Navigator.pop(context);

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            height: MediaQuery.of(ctx).size.height * 0.75,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.qr_code_2, color: Color(0xFFD97706), size: 22),
                        const SizedBox(width: 8),
                        Text(
                          'QR & PDF HISTORY (${client.unitNumber})',
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: AppColors.labelColor),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: const Color(0xFFF59E0B)),
                  ),
                  child: Text(
                    '${versions.length} QR/PDF Snapshots Saved for ${client.clientName}',
                    style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: versions.isEmpty
                      ? const Center(child: Text('No QR/PDF snapshots saved yet for this site.'))
                      : ListView.separated(
                          itemCount: versions.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (context, idx) {
                            final q = versions[idx];
                            final totalArea = q.items.fold(0.0, (sum, i) => sum + CalculatorUtils.getNormalizedAreaSqFt(i));
                            final verName = QuotationVersionHelper.extractVersionNumber(q.unitNumber) > 0
                                ? 'V${QuotationVersionHelper.extractVersionNumber(q.unitNumber)}'
                                : 'V${idx + 1}';

                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFFCD34D), width: 1.0),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD97706),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          '$verName • ${q.unitNumber}',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10.5),
                                        ),
                                      ),
                                      Text(
                                        '₹${CalculatorUtils.formatIndianCurrency(q.manualAmount > 0 ? q.manualAmount : q.totalAmount)}',
                                        style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF15803D), fontSize: 14),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '• Date: ${q.date.isNotEmpty ? q.date : "N/A"} | Area: ${totalArea.toStringAsFixed(2)} m² (${q.items.length} Rooms)',
                                    style: const TextStyle(fontSize: 10, color: Colors.black87),
                                  ),
                                  Text(
                                    '• Board: ${q.sheetName ?? "Gypsum Board"} (${q.companyBrand ?? "PCM WAYANAD"}) • Channel: ${q.channelBrand ?? "Gyproc Ultra"}',
                                    style: const TextStyle(fontSize: 9.5, color: Colors.black54),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                        label: const Text('DELETE', style: TextStyle(color: Colors.red, fontSize: 10.5, fontWeight: FontWeight.bold)),
                                        onPressed: () async {
                                          if (q.id != null && q.id! > 0) {
                                            await DatabaseService.instance.deleteQuotation(q.id!);
                                          }
                                          setSheetState(() {
                                            versions.removeAt(idx);
                                          });
                                          onRefresh();
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton.icon(
                                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706)),
                                        icon: const Icon(Icons.edit_note, size: 16, color: Colors.white),
                                        label: const Text('OPEN / EDIT', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          onLoadQuotation(q);
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
