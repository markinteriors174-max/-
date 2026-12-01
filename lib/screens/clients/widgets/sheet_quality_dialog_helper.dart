import 'package:flutter/material.dart';
import '../../../models/quotation.dart';
import '../../../theme/app_theme.dart';
import '../../../services/customer_sync_service.dart';
import '../../calculator/brands/ceiling_board_brands.dart';

class SheetQualityDialogHelper {
  static final List<String> _customSheetNames = [];
  static final List<String> _customBrandNames = [];

  static void _showAddCustomDialog(BuildContext context, String title, Function(String) onAdded) {
    final inputCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text('Add Custom $title', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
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

  static void _openPickerBottomSheet(
    BuildContext context,
    String title,
    List<String> items,
    String currentVal,
    Function(String) onSelect,
    Function(String) onAddCustom,
  ) {
    final searchCtrl = TextEditingController();
    List<String> filtered = List.from(items);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setPickerState) {
          return Container(
            height: MediaQuery.of(ctx).size.height * 0.65,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Select $title', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.labelColor)),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: searchCtrl,
                  decoration: AppStyles.inputDecoration('Search $title...').copyWith(
                    prefixIcon: const Icon(Icons.search, size: 18),
                  ),
                  onChanged: (val) {
                    setPickerState(() {
                      filtered = items.where((i) => i.toLowerCase().contains(val.toLowerCase())).toList();
                    });
                  },
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    Navigator.pop(ctx);
                    _showAddCustomDialog(context, title, onAddCustom);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E8FF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFC084FC)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_circle_outline, size: 18, color: Colors.purple),
                        const SizedBox(width: 8),
                        Text('+ Add / More $title', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.purple, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, idx) {
                      final item = filtered[idx];
                      final isSelected = item == currentVal;
                      return ListTile(
                        dense: true,
                        title: Text(item, style: TextStyle(fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600, color: isSelected ? Colors.purple.shade900 : Colors.black87)),
                        trailing: isSelected ? const Icon(Icons.check_circle, color: Colors.purple, size: 18) : null,
                        onTap: () {
                          onSelect(item);
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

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
                  InkWell(
                    onTap: () {
                      _openPickerBottomSheet(
                        ctx,
                        'Board / Sheet Name',
                        allSheetNames,
                        sheetNameCtrl.text,
                        (selected) => setState(() => sheetNameCtrl.text = selected),
                        (custom) {
                          _customSheetNames.add(custom);
                          setState(() {
                            allSheetNames.add(custom);
                            sheetNameCtrl.text = custom;
                          });
                        },
                      );
                    },
                    child: IgnorePointer(
                      child: TextField(
                        controller: sheetNameCtrl,
                        decoration: AppStyles.inputDecoration('Sheet / Board Name').copyWith(
                          suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.purple),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Company / Brand Name (ബ്രാൻഡ്)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () {
                      _openPickerBottomSheet(
                        ctx,
                        'Company / Brand Name',
                        allBrandNames,
                        companyBrandCtrl.text,
                        (selected) => setState(() => companyBrandCtrl.text = selected),
                        (custom) {
                          _customBrandNames.add(custom);
                          setState(() {
                            allBrandNames.add(custom);
                            companyBrandCtrl.text = custom;
                          });
                        },
                      );
                    },
                    child: IgnorePointer(
                      child: TextField(
                        controller: companyBrandCtrl,
                        decoration: AppStyles.inputDecoration('Company / Brand Name').copyWith(
                          suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.blue),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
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
                  const SizedBox(height: 14),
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
