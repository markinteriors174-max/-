import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../helpers/extra_work/extra_work_item.dart';

class ExtraWorkFormDialog extends StatefulWidget {
  final ExtraWorkItem? initialItem;
  final ValueChanged<ExtraWorkItem> onSave;

  const ExtraWorkFormDialog({super.key, this.initialItem, required this.onSave});

  static Future<void> show(BuildContext context, {ExtraWorkItem? initialItem, required ValueChanged<ExtraWorkItem> onSave}) {
    return showDialog(context: context, builder: (ctx) => ExtraWorkFormDialog(initialItem: initialItem, onSave: onSave));
  }

  @override
  State<ExtraWorkFormDialog> createState() => _ExtraWorkFormDialogState();
}

class _ExtraWorkFormDialogState extends State<ExtraWorkFormDialog> {
  late TextEditingController _descCtrl, _amtCtrl;
  late String _dateStr;
  late bool _isApproved;

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _descCtrl = TextEditingController(text: item?.description ?? '');
    _amtCtrl = TextEditingController(text: item != null ? item.amount.toStringAsFixed(0) : '');
    _dateStr = item?.date ?? DateTime.now().toString().split(' ').first;
    _isApproved = item?.isApproved ?? true;
  }

  @override
  void dispose() {
    _descCtrl.dispose(); _amtCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final desc = _descCtrl.text.trim();
    if (desc.isEmpty) return;
    final amt = double.tryParse(_amtCtrl.text.trim()) ?? 0.0;
    final item = ExtraWorkItem(
      id: widget.initialItem?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      description: desc, amount: amt, date: _dateStr, isApproved: _isApproved,
    );
    widget.onSave(item);
    Navigator.pop(context);
  }

  Widget _buildInput(String label, TextEditingController ctrl, {bool isNum = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNum ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.labelColor, fontWeight: FontWeight.bold, fontSize: 12),
        filled: true, fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialItem == null ? 'Add Extra Work Item' : 'Edit Extra Work Item', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildInput('Description (e.g. Additional Cove Light)', _descCtrl),
            const SizedBox(height: 10),
            _buildInput('Amount (₹)', _amtCtrl, isNum: true),
            const SizedBox(height: 10),
            SwitchListTile(
              title: const Text('Approved / Agreed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87)),
              value: _isApproved, activeThumbColor: AppColors.resultGreen,
              onChanged: (val) => setState(() => _isApproved = val),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryButton, foregroundColor: Colors.white), onPressed: _submit, child: const Text('SAVE', style: TextStyle(fontWeight: FontWeight.bold))),
      ],
    );
  }
}
