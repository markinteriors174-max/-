import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../models/quotation.dart';
import '../../../theme/app_theme.dart';
import '../../../services/customer_sync_service.dart';
import '../../../services/database_service.dart';
import '../../calculator/brands/ceiling_board_brands.dart';
import '../helpers/sheet_quality_database_helper.dart';

class SheetQualityDialogHelper {
  static final List<String> _customSheetNames = [];
  static final List<String> _customBrandNames = [];

  static void _showAddCustomDialog(BuildContext context, String title, Function(String) onAdded) {
    final inputCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text('Custom $title', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        content: TextField(
          controller: inputCtrl,
          autofocus: true,
          decoration: AppStyles.inputDecoration('Enter $title'),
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
            child: const Text('APPLY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                        Text('+ Custom / Type $title', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.purple, fontSize: 13)),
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
    final spec = SheetQualityDatabaseHelper.getSpecForSheet(quotation.sheetName ?? 'Gypsum Board');

    bool isWaterproof = quotation.isWaterproof;
    bool isFireResistant = quotation.isFireResistant;

    final sheetNameCtrl = TextEditingController(text: quotation.sheetName ?? spec.sheetName);
    final companyBrandCtrl = TextEditingController(text: quotation.companyBrand ?? 'PCM WAYANAD');
    final widthCtrl = TextEditingController(text: quotation.sheetWidth ?? spec.width);
    final lengthCtrl = TextEditingController(text: quotation.sheetLength ?? spec.length);
    final thicknessCtrl = TextEditingController(text: quotation.sheetThickness ?? spec.thickness);
    final fireResistanceCtrl = TextEditingController(text: quotation.fireResistance ?? (isFireResistant ? spec.fireResistance : 'Non-fire rated standard core'));
    final moistureResistanceCtrl = TextEditingController(text: quotation.moistureResistance ?? (isWaterproof ? spec.moistureResistance : 'No Waterproof (Dry Interior Use Only)'));
    final warrantyCtrl = TextEditingController(text: quotation.companyWarranty ?? spec.companyWarranty);
    final qualitySummaryCtrl = TextEditingController(text: quotation.qualitySummary ?? SheetQualityDatabaseHelper.enrichBrandQuality(companyBrandCtrl.text, spec.qualitySummary));

    void autoFillSheetSpecs(String sheetName, StateSetter setState) {
      final s = SheetQualityDatabaseHelper.getSpecForSheet(sheetName);
      setState(() {
        sheetNameCtrl.text = sheetName;
        widthCtrl.text = s.width;
        lengthCtrl.text = s.length;
        thicknessCtrl.text = s.thickness;
        isWaterproof = s.isWaterproof;
        isFireResistant = s.isFireResistant;
        fireResistanceCtrl.text = isFireResistant ? s.fireResistance : 'Non-fire rated standard core';
        moistureResistanceCtrl.text = isWaterproof ? s.moistureResistance : 'No Waterproof (Dry Interior Use Only)';
        warrantyCtrl.text = s.companyWarranty;
        qualitySummaryCtrl.text = SheetQualityDatabaseHelper.enrichBrandQuality(companyBrandCtrl.text, s.qualitySummary);
      });
    }

    void autoFillBrandSpecs(String brandName, StateSetter setState) {
      setState(() {
        companyBrandCtrl.text = brandName;
        final s = SheetQualityDatabaseHelper.getSpecForSheet(sheetNameCtrl.text);
        qualitySummaryCtrl.text = SheetQualityDatabaseHelper.enrichBrandQuality(brandName, s.qualitySummary);
      });
    }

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
                        (selected) => autoFillSheetSpecs(selected, setState),
                        (custom) {
                          _customSheetNames.add(custom);
                          allSheetNames.add(custom);
                          autoFillSheetSpecs(custom, setState);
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
                  const SizedBox(height: 12),
                  const Text('Company / Brand Name (ബ്രാൻഡ്)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: () {
                      _openPickerBottomSheet(
                        ctx,
                        'Company / Brand Name',
                        allBrandNames,
                        companyBrandCtrl.text,
                        (selected) => autoFillBrandSpecs(selected, setState),
                        (custom) {
                          _customBrandNames.add(custom);
                          allBrandNames.add(custom);
                          autoFillBrandSpecs(custom, setState);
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
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            final widths = SheetQualityDatabaseHelper.getAvailableWidths(sheetNameCtrl.text);
                            _openPickerBottomSheet(
                              ctx,
                              'Width (വീതി)',
                              widths,
                              widthCtrl.text,
                              (selected) => setState(() => widthCtrl.text = selected),
                              (custom) => setState(() => widthCtrl.text = custom),
                            );
                          },
                          child: IgnorePointer(
                            child: TextField(
                              controller: widthCtrl,
                              decoration: AppStyles.inputDecoration('Width (വീതി)').copyWith(
                                suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.amber),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            final lengths = SheetQualityDatabaseHelper.getAvailableLengths(sheetNameCtrl.text);
                            _openPickerBottomSheet(
                              ctx,
                              'Length (നീളം)',
                              lengths,
                              lengthCtrl.text,
                              (selected) => setState(() => lengthCtrl.text = selected),
                              (custom) => setState(() => lengthCtrl.text = custom),
                            );
                          },
                          child: IgnorePointer(
                            child: TextField(
                              controller: lengthCtrl,
                              decoration: AppStyles.inputDecoration('Length (നീളം)').copyWith(
                                suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.green),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () {
                      final thicknesses = SheetQualityDatabaseHelper.getAvailableThicknesses(sheetNameCtrl.text);
                      _openPickerBottomSheet(
                        ctx,
                        'Thickness (തിക്ക്നെസ്സ്)',
                        thicknesses,
                        thicknessCtrl.text,
                        (selected) => setState(() => thicknessCtrl.text = selected),
                        (custom) => setState(() => thicknessCtrl.text = custom),
                      );
                    },
                    child: IgnorePointer(
                      child: TextField(
                        controller: thicknessCtrl,
                        decoration: AppStyles.inputDecoration('Thickness (തിക്ക്നെസ്സ്)').copyWith(
                          suffixIcon: const Icon(Icons.arrow_drop_down, color: Colors.red),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Checkbox Toggles for Waterproof and Fire Resistance
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: Colors.purple,
                    title: const Text('Waterproof / Moisture Protection', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    subtitle: Text(isWaterproof ? 'Waterproof / Moisture resistant active' : 'No Waterproof (Dry Interior Use Only)', style: TextStyle(fontSize: 10, color: isWaterproof ? Colors.green.shade800 : Colors.red.shade800, fontWeight: FontWeight.bold)),
                    value: isWaterproof,
                    onChanged: (val) {
                      final newVal = val ?? false;
                      final s = SheetQualityDatabaseHelper.getSpecForSheet(sheetNameCtrl.text);
                      setState(() {
                        isWaterproof = newVal;
                        moistureResistanceCtrl.text = newVal ? s.moistureResistance : 'No Waterproof (Dry Interior Use Only)';
                      });
                    },
                  ),

                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: Colors.purple,
                    title: const Text('Fire Resistant Core', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    subtitle: Text(isFireResistant ? 'Fire-retardant / Non-combustible core' : 'Non-fire rated standard core', style: TextStyle(fontSize: 10, color: isFireResistant ? Colors.green.shade800 : Colors.grey.shade700, fontWeight: FontWeight.bold)),
                    value: isFireResistant,
                    onChanged: (val) {
                      final newFire = val ?? false;
                      final s = SheetQualityDatabaseHelper.getSpecForSheet(sheetNameCtrl.text);
                      setState(() {
                        isFireResistant = newFire;
                        fireResistanceCtrl.text = newFire ? s.fireResistance : 'Non-fire rated standard core';
                      });
                    },
                  ),

                  const SizedBox(height: 8),
                  TextField(
                    controller: fireResistanceCtrl,
                    decoration: AppStyles.inputDecoration('Fire Resistance (അഗ്നി പ്രതിരോധം)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: moistureResistanceCtrl,
                    decoration: AppStyles.inputDecoration('Waterproof / Moisture %'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: warrantyCtrl,
                    decoration: AppStyles.inputDecoration('Company Warranty (കമ്പനി വാറന്റി)'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: qualitySummaryCtrl,
                    maxLines: 2,
                    decoration: AppStyles.inputDecoration('Quality Summary (ക്വാളിറ്റി വിവരണം)'),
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
                    fireResistance: fireResistanceCtrl.text.trim(),
                    moistureResistance: moistureResistanceCtrl.text.trim(),
                    companyWarranty: warrantyCtrl.text.trim(),
                    qualitySummary: qualitySummaryCtrl.text.trim(),
                    isWaterproof: isWaterproof,
                    isFireResistant: isFireResistant,
                  );
                  await CustomerSyncService.instance.saveQuotationToCloud(updated);
                  if (!kIsWeb) {
                    await DatabaseService.instance.saveFullQuotation(updated);
                  }
                  onSaved(updated);
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('✓ Sheet Quality applied to ${updated.clientName} (${updated.unitNumber}) PDF!'),
                        backgroundColor: const Color(0xFF15803D),
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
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
