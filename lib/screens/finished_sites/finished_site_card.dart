import 'package:flutter/material.dart';
import '../../models/quotation.dart';
import '../../utils/calculator_utils.dart';
import '../../services/client_service.dart';

class FinishedSiteCard extends StatelessWidget {
  final Quotation quotation;
  final VoidCallback onPdfView;
  final VoidCallback onRestore;

  const FinishedSiteCard({
    super.key,
    required this.quotation,
    required this.onPdfView,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final finishedDateStr = quotation.finishedAt != null
        ? '${quotation.finishedAt!.day}/${quotation.finishedAt!.month}/${quotation.finishedAt!.year}'
        : quotation.date;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF166534), width: 1.8),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF166534),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        ClientService.normalizeUnitNumber(quotation.unitNumber),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.8),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle, size: 12, color: Color(0xFF166534)),
                          SizedBox(width: 4),
                          Text('FINISHED & PAID', style: TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.w900, fontSize: 9.5)),
                        ],
                      ),
                    ),
                  ],
                ),
                Text(
                  finishedDateStr,
                  style: const TextStyle(color: Colors.black45, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              quotation.clientName.toUpperCase(),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF14532D), letterSpacing: 0.4),
            ),
            if (quotation.clientLocation.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 13, color: Colors.black54),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      quotation.clientLocation,
                      style: const TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            const Divider(height: 1, thickness: 1, color: Colors.black12),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TOTAL CONTRACT', style: TextStyle(color: Colors.black54, fontSize: 9, fontWeight: FontWeight.bold)),
                    Text(
                      '₹${CalculatorUtils.formatIndianCurrency(quotation.totalAmount)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 13),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('BALANCE DUE', style: TextStyle(color: Color(0xFF166534), fontSize: 9, fontWeight: FontWeight.w900)),
                    const Text(
                      '₹0.00',
                      style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF166534), fontSize: 16),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0284C7),
                      side: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.picture_as_pdf, size: 15),
                    label: const Text('PDF / VIEW', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    onPressed: onPdfView,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4338CA),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.folder_open, size: 15),
                    label: const Text('SITE FOLDER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    onPressed: onRestore,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
