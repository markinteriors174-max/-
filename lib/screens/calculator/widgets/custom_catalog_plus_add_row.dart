import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class CustomCatalogPlusAddRow extends StatelessWidget {
  final String label;
  final VoidCallback onAdd;

  const CustomCatalogPlusAddRow({
    super.key,
    required this.label,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.black, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.0),
          ),
        ),
        const SizedBox(width: 6),
        TextButton.icon(
          onPressed: onAdd,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.border,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.add, size: 14),
          label: const Text('+ Add', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }
}
