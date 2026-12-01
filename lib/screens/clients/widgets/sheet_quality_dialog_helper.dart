import 'package:flutter/material.dart';
import '../../../models/quotation.dart';
import '../../../theme/app_theme.dart';
import '../../../services/customer_sync_service.dart';

class SheetQualityDialogHelper {
  static void showSheetQualityDialog(
    BuildContext context,
    Quotation quotation,
    Function(Quotation) onSaved,
  ) {
    final sheetNameCtrl = TextEditingController(text: quotation.sheetName ?? 'Gypsum Board');
    final companyBrandCtrl = TextEditingController(text: quotation.companyBrand ?? 'PCM WAYANAD');
    final widthCtrl = TextEditingController(text: quotation.sheetWidth ?? '4 Ft');
    final lengthCtrl = TextEditingController(text: quotation.sheetLength ?? '6 Ft');
    final thicknessCtrl = TextEditingController(text: quotation.sheetThickness ?? '12 mm');

    final List<String> sheetPresets = ['Gypsum Board', 'Insu Board', 'P-Board / PVC', 'WPC', 'Louvers', 'Plywood'];
    final List<String> brandPresets = ['PCM WAYANAD', 'Premium Ceiling Masters', 'Gyproc', 'Jindal', 'Two Steel', 'JK', 'Expert'];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.layers_outlined, color: Color(0xFFC084FC), size: 22),
            SizedBox(width: 8),
            Text('SHEET QUALITY SETUP', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.labelColor)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sheet / Board Name (ബോർഡ് തരം)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
              const SizedBox(height: 4),
              TextField(
                controller: sheetNameCtrl,
                decoration: AppStyles.inputDecoration('Sheet / Board Name'),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: sheetPresets.map((preset) => InkWell(
                  onTap: () => sheetNameCtrl.text = preset,
                  child: Chip(
                    label: Text(preset, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
                    backgroundColor: const Color(0xFFF3E8FF),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 12),
              const Text('Company / Brand Name (ബ്രാൻഡ്)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
              const SizedBox(height: 4),
              TextField(
                controller: companyBrandCtrl,
                decoration: AppStyles.inputDecoration('Company / Brand Name'),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: brandPresets.map((preset) => InkWell(
                  onTap: () => companyBrandCtrl.text = preset,
                  child: Chip(
                    label: Text(preset, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold)),
                    backgroundColor: const Color(0xFFEFF6FF),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: widthCtrl,
                      decoration: AppStyles.inputDecoration('Width (വീതി)'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: lengthCtrl,
                      decoration: AppStyles.inputDecoration('Length (നീളം)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: thicknessCtrl,
                decoration: AppStyles.inputDecoration('Thickness (തിക്ക്നെസ്സ്)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC084FC)),
            onPressed: () async {
              final updated = quotation.copyWith(
                sheetName: sheetNameCtrl.text.trim(),
                companyBrand: companyBrandCtrl.text.trim(),
                sheetWidth: widthCtrl.text.trim(),
                sheetLength: lengthCtrl.text.trim(),
                sheetThickness: thicknessCtrl.text.trim(),
              );
              await CustomerSyncService.instance.saveQuotationToCloud(updated);
              onSaved(updated);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('SAVE & APPLY TO PDF', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
