import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/pdf_utils/receipt_builder.dart';
import '../../calculator/pdf_preview_screen.dart';
import 'site_expense_dialog_helper.dart';
import 'site_wages_dialog_helper.dart';
import 'rental_days_dialog_helper.dart';
import 'shop_debt_storage_helper.dart';

class SiteProfitDialogHelper {
  static void showProfitDialog(BuildContext context, Client client, VoidCallback onUpdated) async {
    final shopData = await ShopDebtStorageHelper.loadData(client.unitNumber);
    final expenses = await SiteExpenseDialogHelper.loadExpenses(client.unitNumber);
    final wages = await SiteWagesDialogHelper.loadWages(client.unitNumber);
    final rentals = await RentalDaysDialogHelper.loadRentalEntries(client.unitNumber);

    List<Map<String, dynamic>> itemized = [];
    for (var s in shopData.items) {
      itemized.add({'name': 'Shop: ${s.shopName}', 'amount': s.amount});
    }
    if (shopData.vehicleCharge > 0) {
      itemized.add({'name': 'Vehicle / വണ്ടി കൂലി', 'amount': shopData.vehicleCharge});
    }
    for (var e in expenses) {
      itemized.add({'name': 'Exp: ${e.description}', 'amount': e.amount});
    }
    for (var w in wages) {
      itemized.add({'name': 'Wage: ${w.workerName}', 'amount': w.netPayable});
    }
    for (var r in rentals) {
      itemized.add({'name': 'Rental: ${r.itemName}', 'amount': r.netAmount});
    }

    final double totalShops = shopData.totalShopDebts;
    final double vehicle = shopData.vehicleCharge;
    final double totalExp = expenses.fold(0.0, (s, i) => s + i.amount);
    final double totalWages = wages.fold(0.0, (s, i) => s + i.netPayable);
    final double totalRentals = rentals.fold(0.0, (s, i) => s + i.netAmount);
    final double combinedExp = totalShops + vehicle + totalExp + totalWages + totalRentals;
    final double income = client.totalContractAmount > 0 ? client.totalContractAmount : client.advanceReceived;
    final double profit = income - combinedExp;

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.8,
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('PROFIT & LOSS (വരവ്, ചെലവ് & ലാഭം)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppColors.labelColor)),
              IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => Navigator.pop(ctx)),
            ]),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFFECFDF5), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF6EE7B7))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Income / വരവ്', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
                  Text('₹${CalculatorUtils.formatIndianCurrency(income)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF059669))),
                ]),
              )),
              const SizedBox(width: 8),
              Expanded(child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: const Color(0xFFFEF2F2), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFFCA5A5))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Expenses / ചിലവ്', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: Color(0xFFB91C1C))),
                  Text('₹${CalculatorUtils.formatIndianCurrency(combinedExp)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFFDC2626))),
                ]),
              )),
            ]),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                itemCount: itemized.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, idx) => ListTile(
                  dense: true,
                  title: Text(itemized[idx]['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                  trailing: Text('₹${CalculatorUtils.formatIndianCurrency(itemized[idx]['amount'])}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Color(0xFFDC2626))),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFFFFFBEB), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFFCD34D))),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Net Profit / ലാഭം:', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 10, color: Color(0xFFB45309))),
                Text('₹${CalculatorUtils.formatIndianCurrency(profit)}', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: profit >= 0 ? const Color(0xFF059669) : Colors.red)),
              ]),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1976D2)),
                icon: const Icon(Icons.picture_as_pdf, color: Colors.white, size: 16),
                label: const Text('PREVIEW PDF (പിഡിഎഫ് പ്രിവ്യൂ)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                onPressed: () async {
                  final bytes = await ReceiptBuilder.generateBytes(
                    receiptNumber: 'PROF-${DateTime.now().millisecondsSinceEpoch}',
                    unitNumber: client.unitNumber,
                    clientName: client.clientName,
                    clientPhone: client.phoneNumber,
                    amountReceived: income,
                    totalPaidToDate: client.advanceReceived,
                    balanceRemaining: profit,
                    paymentMode: 'Financial Statement',
                    notes: 'Expenses: ₹${CalculatorUtils.formatIndianCurrency(combinedExp)} | Net Profit: ₹${CalculatorUtils.formatIndianCurrency(profit)}',
                  );
                  if (bytes != null && ctx.mounted) {
                    Navigator.push(
                      ctx,
                      MaterialPageRoute(
                        builder: (_) => PdfPreviewScreen(pdfBytes: Uint8List.fromList(bytes), fileName: 'FinancialStatement_${client.unitNumber}.pdf'),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
