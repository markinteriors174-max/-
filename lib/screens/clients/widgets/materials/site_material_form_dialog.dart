import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../helpers/materials/site_material_item.dart';
import 'site_material_form_fields.dart';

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
  late TextEditingController _nameCtrl, _ordCtrl, _delCtrl, _retCtrl;
  String _selectedUnit = 'Nos', _dateStr = '';
  final List<String> _units = ['Nos', 'Sheets', 'Bags', 'Boxes', 'Meters', 'kg'];

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _nameCtrl = TextEditingController(text: item?.name ?? '');
    _ordCtrl = TextEditingController(text: item != null ? item.orderedQty.toStringAsFixed(0) : '');
    _delCtrl = TextEditingController(text: item != null ? item.deliveredQty.toStringAsFixed(0) : '');
    _retCtrl = TextEditingController(text: item != null ? item.returnedQty.toStringAsFixed(0) : '0');
    _selectedUnit = item?.unit ?? 'Nos';
    _dateStr = item?.date ?? DateTime.now().toString().split(' ').first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _ordCtrl.dispose(); _delCtrl.dispose(); _retCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final ord = double.tryParse(_ordCtrl.text.trim()) ?? 0.0;
    final del = double.tryParse(_delCtrl.text.trim()) ?? 0.0;
    final ret = double.tryParse(_retCtrl.text.trim()) ?? (ord - del > 0 ? ord - del : 0.0);

    final item = SiteMaterialItem(
      id: widget.initialItem?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: name, orderedQty: ord, deliveredQty: del, returnedQty: ret, unit: _selectedUnit, date: _dateStr,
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
            SiteMaterialFormFields.buildTextField('Item Name (e.g. Gypsum Board)', _nameCtrl, isNum: false),
            Row(children: [Expanded(child: SiteMaterialFormFields.buildTextField('Ordered Qty', _ordCtrl)), const SizedBox(width: 8), Expanded(child: SiteMaterialFormFields.buildTextField('Delivered Qty', _delCtrl))]),
            Row(children: [Expanded(child: SiteMaterialFormFields.buildTextField('Returned Qty', _retCtrl)), const SizedBox(width: 8), Expanded(child: SiteMaterialFormFields.buildUnitDropdown(_selectedUnit, _units, (val) { if (val != null) setState(() => _selectedUnit = val); }))]),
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
