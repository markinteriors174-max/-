import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/calculator_utils.dart';
import '../../../../services/upi_payment_launcher.dart';
import '../../helpers/materials/site_material_item.dart';

class SiteMaterialTile extends StatelessWidget {
  final SiteMaterialItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SiteMaterialTile({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final hasPrice = item.unitPrice > 0;
    final priceStr = hasPrice ? ' • ₹${CalculatorUtils.formatIndianCurrency(item.unitPrice)}/${item.unit} = ₹${CalculatorUtils.formatIndianCurrency(item.totalCost)}' : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade300)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.border), overflow: TextOverflow.ellipsis)),
            if (hasPrice)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('₹${CalculatorUtils.formatIndianCurrency(item.totalCost)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5, color: Color(0xFF15803D))),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: () => UpiPaymentLauncher.launchGPay(context: context, name: item.name, phone: '', amount: item.totalCost),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFF15803D), borderRadius: BorderRadius.circular(4)),
                      child: const Text('GPay', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
          ],
        ),
        subtitle: Text(
          'Ord: ${item.orderedQty.toStringAsFixed(0)} ${item.unit} • Del: ${item.deliveredQty.toStringAsFixed(0)} • Ret: ${item.returnedQty.toStringAsFixed(0)}$priceStr',
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), onPressed: onEdit, constraints: const BoxConstraints(), padding: EdgeInsets.zero),
            const SizedBox(width: 2),
            IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red), onPressed: onDelete, constraints: const BoxConstraints(), padding: EdgeInsets.zero),
          ],
        ),
      ),
    );
  }
}
