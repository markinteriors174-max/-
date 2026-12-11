import 'package:flutter/material.dart';
import '../../../../services/brand_service.dart';
import '../../../../theme/app_theme.dart';
import '../../brands/custom_brand_menu_helper.dart';
import '../../calculator_controller.dart';

class QuickAddBrandSelector extends StatefulWidget {
  final CalculatorController ctrl;
  final bool isCeilingDesign;

  const QuickAddBrandSelector({super.key, required this.ctrl, required this.isCeilingDesign});

  @override
  State<QuickAddBrandSelector> createState() => _QuickAddBrandSelectorState();
}

class _QuickAddBrandSelectorState extends State<QuickAddBrandSelector> {
  @override
  void initState() {
    super.initState();
    BrandService.instance.loadBrands().then((_) { if (mounted) setState(() {}); });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isCeilingDesign) return const SizedBox.shrink();
    final base = widget.ctrl.brandsMap[widget.ctrl.selectedCeilingType] ?? widget.ctrl.brandsMap['Gypsum Board']!;
    final brands = <String>{...base, ...BrandService.instance.customBoardBrands}.toList();
    final initialBrand = (widget.ctrl.selectedBrand != null && brands.contains(widget.ctrl.selectedBrand)) ? widget.ctrl.selectedBrand : null;
    final showAdd = CustomBrandMenuHelper.isWebOrDesktop;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DropdownButtonFormField<String>(
        key: ValueKey('${widget.ctrl.selectedCeilingType}_${brands.length}'),
        isExpanded: true,
        initialValue: initialBrand,
        decoration: AppStyles.inputDecoration('Brand Selection').copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12)),
        items: [
          ...brands.map((val) => DropdownMenuItem(value: val, child: Text(val, style: const TextStyle(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis, maxLines: 1))),
          if (showAdd) const DropdownMenuItem(value: CustomBrandMenuHelper.addSentinel, child: Text('+ Add Brand', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFB45309)))),
        ],
        onChanged: (v) async {
          if (v == CustomBrandMenuHelper.addSentinel) {
            final added = await CustomBrandMenuHelper.promptAndSaveCustomBrand(context, isChannel: false);
            if (added != null && mounted) {
              widget.ctrl.updateActiveBrand(added);
              widget.ctrl.notifyUI();
              widget.ctrl.triggerAutoSave();
              setState(() {});
            }
            return;
          }
          if (v != null) widget.ctrl.updateActiveBrand(v);
          widget.ctrl.notifyUI();
          widget.ctrl.triggerAutoSave();
        },
      ),
      if (widget.ctrl.selectedBrand == 'Other' || widget.ctrl.selectedBrand == 'More') ...[
        const SizedBox(height: 8),
        TextField(controller: widget.ctrl.brandController, decoration: const InputDecoration(labelText: 'Enter Custom Brand', border: OutlineInputBorder()), style: const TextStyle(fontWeight: FontWeight.bold), onChanged: (_) => widget.ctrl.triggerAutoSave()),
      ],
      const SizedBox(height: 15),
    ]);
  }
}
