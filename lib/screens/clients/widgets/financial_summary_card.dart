import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../widgets/payment_terms_three_stage_card.dart';

class FinancialSummaryCard extends StatelessWidget {
  final double totalContract;
  final double advanceReceived;
  final double totalLaborCost;
  final double balanceDue;

  const FinancialSummaryCard({
    super.key,
    required this.totalContract,
    required this.advanceReceived,
    required this.totalLaborCost,
    required this.balanceDue,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      GridView.count(
        crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.8, mainAxisSpacing: 8, crossAxisSpacing: 12,
        children: [
          _buildFinanceItem('TOTAL CONTRACT', totalContract, AppColors.border),
          _buildFinanceItem('TOTAL RECEIVED', advanceReceived, AppColors.resultGreen),
          _buildFinanceItem('TOTAL LABOR COST', totalLaborCost, Colors.blueGrey),
          _buildFinanceItem('BALANCE DUE', balanceDue, balanceDue > 0 ? AppColors.alertRed : AppColors.resultGreen, isBalance: true),
        ],
      ),
      const SizedBox(height: 8),
      PaymentTermsThreeStageCard(quotationTotal: totalContract, totalPaid: advanceReceived),
    ]);
  }

  Widget _buildFinanceItem(String label, double amount, Color amountColor, {bool isBalance = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isBalance ? AppColors.alertRed : AppColors.labelColor,
            fontSize: isBalance ? 10 : 8.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '₹${CalculatorUtils.formatIndianCurrency(amount)}',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: amountColor,
                fontSize: isBalance ? 19 : 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
