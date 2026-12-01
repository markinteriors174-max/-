import 'package:flutter/material.dart';
import '../../../models/quotation.dart';
import '../../../theme/app_theme.dart';
import '../../../services/customer_sync_service.dart';
import '../../calculator/brands/ceiling_board_brands.dart';

class SheetQualityDialogHelper {
  static final List<String> _customSheetNames = [];
  static final List<String> _customBrandNames = [];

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

    final List<String> allSheetNames = [
      ...CeilingBoardBrands.ceilingBoardMap.keys.where((k) => k != 'Other'),
      ..._customSheetNames,
    ].toSet().toList();

    final List<String> allBrandNames = [
      'PCM WAYANAD',
      'Premium Ceiling Masters',
      ...CeilingBoardBrands.brands,
      ..._customBrandNames,
    ].toSet().toList();

    void addCustomItem(BuildContext ctx, String title, Function(String) onAdded) {
      final inputCtrl = TextEditingController();
      showDialog(
        context: ctx,
        builder: (dialogCtx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text('Add New $title', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          content: TextField(
            controller: inputCtrl,
            autofocus: true,
            decoration: AppStyles.inputDecoration('Enter Name'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC084FC)),
              onPressed: () {
                final val = inputCtrl.text.trim();
                if (val.isNotEmpty) {
                  onAdded(val);
                }
                Navigator.pop(dialogCtx);
              },
              child: const Text('ADD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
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
                    children: [
                      ...allSheetNames.map((preset) => InkWell(
                        onTap: () {
                          setState(() {
                            sheetNameCtrl.text = preset;
                          });
                        },
                        child: Chip(
                          label: Text(preset, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: sheetNameCtrl.text == preset ? Colors.purple.shade900 : Colors.black87)),
                          backgroundColor: sheetNameCtrl.text == preset ? const Color(0xFFE9D5FF) : const Color(0xFFF3E8FF),
                        ),
                      )),
                      InkWell(
                        onTap: () {
                          addCustomItem(ctx, 'Board / Sheet Name', (val) {
                            setState(() {
                              _customSheetNames.add(val);
                              allSheetNames.add(val);
                              sheetNameCtrl.text = val;
                            });
                          });
                        },
                        child: const Chip(
                          avatar: Icon(Icons.add, size: 14, color: Colors.purple),
                          label: Text('+ Add / More', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Colors.purple)),
                          backgroundColor: Color(0xFFF3E8FF),
                        ),
                      ),
                    ],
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
                    children: [
                      ...allBrandNames.map((preset) => InkWell(
                        onTap: () {
                          setState(() {
                            companyBrandCtrl.text = preset;
                          });
                        },
                        child: Chip(
                          label: Text(preset, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: companyBrandCtrl.text == preset ? Colors.blue.shade900 : Colors.black87)),
                          backgroundColor: companyBrandCtrl.text == preset ? const Color(0xFFBFDBFE) : const Color(0xFFEFF6FF),
                        ),
                      )),
                      InkWell(
                        onTap: () {
                          addCustomItem(ctx, 'Company / Brand Name', (val) {
                            setState(() {
                              _customBrandNames.add(val);
                              allBrandNames.add(val);
                              companyBrandCtrl.text = val;
                            });
                          });
                        },
                        child: const Chip(
                          avatar: Icon(Icons.add, size: 14, color: Colors.blue),
                          label: Text('+ Add / More', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Colors.blue)),
                          backgroundColor: Color(0xFFEFF6FF),
                        ),
                      ),
                    ],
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
          );
        },
      ),
    );
  }
}
