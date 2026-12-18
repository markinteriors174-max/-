import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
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
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade300)),
      child: ListTile(
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.border)),
        subtitle: Text(
          'Ordered: ${item.orderedQty.toStringAsFixed(0)} ${item.unit} • Delivered: ${item.deliveredQty.toStringAsFixed(0)} • Ret: ${item.returnedQty.toStringAsFixed(0)} • Bal: ${item.remainingQty.toStringAsFixed(0)}',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black87),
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
