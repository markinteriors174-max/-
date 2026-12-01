import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../services/customer_sync_service.dart';
import 'site_expense_dialog_helper.dart';
import 'site_wages_dialog_helper.dart';
import 'rental_days_dialog_helper.dart';

class SiteProfitDialogHelper {
  static String _getKey(String unitNumber) {
    final clean = unitNumber.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();
    return 'pcm_site_target_profit_$clean';
  }

  static Future<double> loadTargetProfit(String unitNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final val = prefs.getDouble(_getKey(unitNumber));
      if (val != null && val > 0) return val;
      final cloudVal = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'targetProfit');
      if (cloudVal != null && cloudVal is num) return cloudVal.toDouble();
    } catch (_) {}
    return 0.0;
  }

  static Future<void> saveTargetProfit(String unitNumber, double targetAmount) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_getKey(unitNumber), targetAmount);
      CustomerSyncService.instance.syncCustomFieldToCloud(
        unitNumber,
        'targetProfit',
        targetAmount,
      ).catchError((_) {});
    } catch (_) {}
  }

  static void showProfitDialog(
    BuildContext context,
    Client client,
    VoidCallback onUpdated,
  ) async {
    final double targetProfit = await loadTargetProfit(client.unitNumber);
    final targetCtrl = TextEditingController(text: targetProfit > 0 ? targetProfit.toString() : '');

    final expenses = await SiteExpenseDialogHelper.loadExpenses(client.unitNumber);
    final wages = await SiteWagesDialogHelper.loadWages(client.unitNumber);
    final rentals = await RentalDaysDialogHelper.loadRentalEntries(client.unitNumber);

    final double totalExpenses = expenses.fold(0.0, (sum, i) => sum + i.amount);
    final double totalWages = wages.fold(0.0, (sum, i) => sum + i.netPayable);
    final double totalRentals = rentals.fold(0.0, (sum, i) => sum + i.netAmount);

    final double combinedExpenses = totalExpenses + totalWages + totalRentals;
    final double totalIncome = client.totalContractAmount > 0 ? client.totalContractAmount : 0.0;
    final double calculatedProfit = totalIncome - combinedExpenses;

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final double userTarget = double.tryParse(targetCtrl.text.trim()) ?? 0.0;

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.80,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.insights, color: Color(0xFFD97706), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'SITE PROFIT & LOSS (വരവ്, ചെലവ് & ലാഭം)',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.labelColor),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Text('Internal contractor financial summary (Excluded from PDF)', style: TextStyle(fontSize: 10, color: Colors.black54)),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFF6EE7B7)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('TOTAL INCOME (വരവ്)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF047857))),
                              const SizedBox(height: 4),
                              Text('₹${CalculatorUtils.formatIndianCurrency(totalIncome)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF059669))),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFFCA5A5)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('TOTAL EXPENSE (ചെലവ്)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFB91C1C))),
                              const SizedBox(height: 4),
                              Text('₹${CalculatorUtils.formatIndianCurrency(combinedExpenses)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFFDC2626))),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFCD34D)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('EXPENSE BREAKDOWN (ചെലവ് വിവരണം):', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFFB45309))),
                        const SizedBox(height: 6),
                        Text('• Material & Site Expenses: ₹${CalculatorUtils.formatIndianCurrency(totalExpenses)}', style: const TextStyle(fontSize: 10.5, color: Colors.black87)),
                        Text('• Worker Wages (കൂലി): ₹${CalculatorUtils.formatIndianCurrency(totalWages)}', style: const TextStyle(fontSize: 10.5, color: Colors.black87)),
                        Text('• Rental Equipment: ₹${CalculatorUtils.formatIndianCurrency(totalRentals)}', style: const TextStyle(fontSize: 10.5, color: Colors.black87)),
                        const Divider(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('CALCULATED PROFIT (ലാഭം):', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF047857), fontSize: 12)),
                            Text('₹${CalculatorUtils.formatIndianCurrency(calculatedProfit)}', style: TextStyle(fontWeight: FontWeight.w900, color: calculatedProfit >= 0 ? const Color(0xFF059669) : Colors.red, fontSize: 16)),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  TextField(
                    controller: targetCtrl,
                    keyboardType: TextInputType.number,
                    decoration: AppStyles.inputDecoration('Maximum Profit Target (മാക്സിമം ലാഭമുള്ള എമൗണ്ട് ₹)'),
                    onChanged: (_) => setSheetState(() {}),
                  ),
                  if (userTarget > 0) ...[
                    const SizedBox(height: 6),
                    Text('• Profit Target Status: ${userTarget <= calculatedProfit ? "Target Met! ✓" : "₹${CalculatorUtils.formatIndianCurrency(userTarget - calculatedProfit)} required to reach target"}', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: userTarget <= calculatedProfit ? const Color(0xFF059669) : Colors.amber.shade900)),
                  ],

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706)),
                      icon: const Icon(Icons.check_circle, color: Colors.white, size: 18),
                      label: const Text('SAVE PROFIT TARGET (സേവ് ചെയ്യുക)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      onPressed: () async {
                        await saveTargetProfit(client.unitNumber, userTarget);
                        onUpdated();
                        if (ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✓ Profit Target saved to Firebase & Local Cache!'),
                              backgroundColor: Color(0xFFD97706),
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
        },
      ),
    );
  }
}
