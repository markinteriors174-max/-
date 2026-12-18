import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../helpers/materials/site_material_item.dart';
import 'site_material_catalog_helper.dart';
import 'site_material_picker_fields.dart';
import 'site_material_qty_fields.dart';

class SiteMaterialFormDialog extends StatefulWidget {
  final SiteMaterialItem? initialItem;
  final ValueChanged<SiteMaterialItem> onSave;

  const SiteMaterialFormDialog({super.key, this.initialItem, required this.onSave});

  static Future<void> show(BuildContext context, {SiteMaterialItem? initialItem, required ValueChanged<SiteMaterialItem> onSave}) {
    return showDialog(context: context, builder: (ctx) => SiteMaterialFormDialog(initialItem: initialItem, onSave: onSave));
  }

  @override
  State<SiteMaterialFormDialog> createState() => _SiteMaterialFormDialogState();
}

class _SiteMaterialFormDialogState extends State<SiteMaterialFormDialog> {
  late TextEditingController _customNameCtrl, _ordCtrl, _delCtrl, _retCtrl, _priceCtrl;
  String _selectedCategory = 'Gypsum Board Ceiling', _selectedItemName = '+ Custom / Add New Item', _selectedUnit = 'Nos', _dateStr = '';
  bool _isCustom = true;
  Map<String, List<Map<String, dynamic>>> _catalog = {};
  final List<String> _units = ['Nos', 'Sheets', 'Lengths', 'Boxes', 'Bags', 'Rolls', 'Packets', 'Meters', 'kg'];

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _customNameCtrl = TextEditingController(text: item?.name ?? '');
    _ordCtrl = TextEditingController(text: item != null ? item.orderedQty.toStringAsFixed(0) : '');
    _delCtrl = TextEditingController(text: item != null ? item.deliveredQty.toStringAsFixed(0) : '');
    _retCtrl = TextEditingController(text: item != null ? item.returnedQty.toStringAsFixed(0) : '0');
    _priceCtrl = TextEditingController(text: item != null && item.unitPrice > 0 ? (item.unitPrice % 1 == 0 ? item.unitPrice.toInt().toString() : item.unitPrice.toString()) : '');
    _selectedUnit = item?.unit ?? 'Nos';
    _dateStr = item?.date ?? DateTime.now().toString().split(' ').first;
    _catalog = SiteMaterialCatalogHelper.getFallbackCatalog();
    _initCatalog();
  }

  void _initCatalog() async {
    final dict = await SiteMaterialCatalogHelper.getCatalog();
    if (mounted && dict.isNotEmpty) {
      setState(() {
        _catalog = dict;
        if (widget.initialItem != null) {
          final name = widget.initialItem!.name;
          for (var entry in dict.entries) {
            if (entry.value.any((i) => i['name'] == name)) { _selectedCategory = entry.key; _selectedItemName = name; _isCustom = false; break; }
          }
        } else if (_catalog.isNotEmpty) {
          _selectedCategory = _catalog.keys.first;
          final items = _catalog[_selectedCategory] ?? [];
          if (items.isNotEmpty) { _selectedItemName = items.first['name'] as String; _selectedUnit = SiteMaterialCatalogHelper.normalizeUnit(items.first['unit'] as String); _isCustom = false; }
        }
      });
    }
  }

  void _onCategoryChanged(String newCat) {
    setState(() {
      _selectedCategory = newCat;
      final items = _catalog[newCat] ?? [];
      if (items.isNotEmpty) { _selectedItemName = items.first['name'] as String; _selectedUnit = SiteMaterialCatalogHelper.normalizeUnit(items.first['unit'] as String); _isCustom = false; }
      else { _selectedItemName = '+ Custom / Add New Item'; _isCustom = true; }
    });
  }

  void _onItemNameChanged(String newName) {
    setState(() {
      _selectedItemName = newName;
      if (newName == '+ Custom / Add New Item') { _isCustom = true; }
      else {
        _isCustom = false;
        final items = _catalog[_selectedCategory] ?? [];
        final match = items.firstWhere((i) => i['name'] == newName, orElse: () => {});
        if (match.isNotEmpty && match['unit'] != null) { _selectedUnit = SiteMaterialCatalogHelper.normalizeUnit(match['unit'] as String); }
      }
    });
  }

  void _submit() {
    final name = _isCustom ? _customNameCtrl.text.trim() : _selectedItemName;
    if (name.isEmpty || name == '+ Custom / Add New Item') return;
    final ord = double.tryParse(_ordCtrl.text.trim()) ?? 0.0;
    final del = double.tryParse(_delCtrl.text.trim()) ?? 0.0;
    final ret = double.tryParse(_retCtrl.text.trim()) ?? 0.0;
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 0.0;

    final item = SiteMaterialItem(
      id: widget.initialItem?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name, orderedQty: ord, deliveredQty: del, returnedQty: ret, unit: _selectedUnit, unitPrice: price, date: _dateStr,
    );
    widget.onSave(item);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialItem == null ? 'Add Material Entry' : 'Edit Material Entry', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SiteMaterialPickerFields(categories: _catalog.keys.toList(), selectedCategory: _selectedCategory, onCategoryChanged: _onCategoryChanged, itemsForCategory: _catalog[_selectedCategory] ?? [], selectedItemName: _selectedItemName, onItemNameChanged: _onItemNameChanged, isCustomItem: _isCustom, customNameCtrl: _customNameCtrl),
            const SizedBox(height: 10),
            SiteMaterialQtyFields(ordCtrl: _ordCtrl, delCtrl: _delCtrl, retCtrl: _retCtrl, priceCtrl: _priceCtrl, selectedUnit: _selectedUnit, units: _units, onUnitChanged: (val) { if (val != null) setState(() => _selectedUnit = val); }, onChanged: () => setState(() {})),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        ElevatedButton(onPressed: _submit, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryButton, foregroundColor: Colors.white), child: const Text('SAVE', style: TextStyle(fontWeight: FontWeight.bold))),
      ],
    );
  }
}
