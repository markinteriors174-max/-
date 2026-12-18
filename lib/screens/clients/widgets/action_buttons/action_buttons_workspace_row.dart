import 'package:flutter/material.dart';
import '../../../../utils/calculator_utils.dart';
import 'action_button_item.dart';

class ActionButtonsWorkspaceRow extends StatelessWidget {
  final VoidCallback? onOpenMaterials;
  final int materialsCount;
  final VoidCallback? onOpenSitePhotos;
  final int photosCount;
  final VoidCallback? onOpenExtraWork;
  final double extraWorkTotal;
  final VoidCallback? onOpenHandoverPdf;

  const ActionButtonsWorkspaceRow({
    super.key,
    this.onOpenMaterials,
    this.materialsCount = 0,
    this.onOpenSitePhotos,
    this.photosCount = 0,
    this.onOpenExtraWork,
    this.extraWorkTotal = 0.0,
    this.onOpenHandoverPdf,
  });

  @override
  Widget build(BuildContext context) {
    final extraFmt = CalculatorUtils.formatIndianCurrency(extraWorkTotal).replaceAll('.00', '');

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (onOpenMaterials != null)
          ActionButtonItem(
            icon: Icons.inventory_2_outlined,
            label: materialsCount > 0 ? 'MATERIALS ($materialsCount)' : 'MATERIALS',
            onTap: onOpenMaterials!,
            bgColor: const Color(0xFF0284C7),
            textColor: Colors.white,
          ),
        if (onOpenSitePhotos != null)
          ActionButtonItem(
            icon: Icons.photo_library_outlined,
            label: photosCount > 0 ? 'SITE PHOTOS ($photosCount)' : 'SITE PHOTOS',
            onTap: onOpenSitePhotos!,
            bgColor: const Color(0xFF7C3AED),
            textColor: Colors.white,
          ),
        if (onOpenExtraWork != null)
          ActionButtonItem(
            icon: Icons.add_circle_outline,
            label: extraWorkTotal > 0 ? 'EXTRA WORK (₹$extraFmt)' : 'EXTRA WORK',
            onTap: onOpenExtraWork!,
            bgColor: const Color(0xFFEA580C),
            textColor: Colors.white,
          ),
        if (onOpenHandoverPdf != null)
          ActionButtonItem(
            icon: Icons.verified_outlined,
            label: 'HANDOVER PDF',
            onTap: onOpenHandoverPdf!,
            bgColor: const Color(0xFF059669),
            textColor: Colors.white,
          ),
      ],
    );
  }
}
