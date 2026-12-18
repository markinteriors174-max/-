import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/calculator_utils.dart';
import '../../helpers/extra_work/extra_work_item.dart';

class ExtraWorkTile extends StatelessWidget {
  final ExtraWorkItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ExtraWorkTile({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: item.isApproved ? Colors.green.shade300 : Colors.amber.shade400)),
      child: ListTile(
        title: Text(item.description, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.border)),
        subtitle: Text(
          '₹${CalculatorUtils.formatIndianCurrency(item.amount)} • ${item.date} • ${item.isApproved ? 'Approved' : 'Pending'}',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: item.isApproved ? const Color(0xFF15803D) : const Color(0xFFB45309)),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), onPressed: onEdit),
            IconButton(icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}
