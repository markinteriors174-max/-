import 'package:flutter/material.dart';
import '../../../../models/client_model.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/calculator_utils.dart';
import '../../helpers/extra_work/extra_work_item.dart';
import '../../helpers/extra_work/extra_work_storage_helper.dart';
import 'extra_work_form_dialog.dart';
import 'extra_work_tile.dart';

class ExtraWorkDialog extends StatefulWidget {
  final Client client;
  final VoidCallback? onRefreshClient;

  const ExtraWorkDialog({super.key, required this.client, this.onRefreshClient});

  static Future<void> show(BuildContext context, {required Client client, VoidCallback? onRefreshClient}) {
    return showDialog(context: context, builder: (ctx) => ExtraWorkDialog(client: client, onRefreshClient: onRefreshClient));
  }

  @override
  State<ExtraWorkDialog> createState() => _ExtraWorkDialogState();
}

class _ExtraWorkDialogState extends State<ExtraWorkDialog> {
  List<ExtraWorkItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await ExtraWorkStorageHelper.loadExtraWork(widget.client.unitNumber);
    if (mounted) setState(() { _items = list; _loading = false; });
  }

  Future<void> _save(List<ExtraWorkItem> updated) async {
    setState(() => _items = updated);
    await ExtraWorkStorageHelper.saveExtraWork(widget.client.unitNumber, updated);
    widget.onRefreshClient?.call();
  }

  void _addOrEdit([ExtraWorkItem? item]) {
    ExtraWorkFormDialog.show(context, initialItem: item, onSave: (savedItem) {
      final list = List<ExtraWorkItem>.from(_items);
      final idx = list.indexWhere((e) => e.id == savedItem.id);
      if (idx >= 0) { list[idx] = savedItem; } else { list.add(savedItem); }
      _save(list);
    });
  }

  void _delete(ExtraWorkItem item) {
    final list = _items.where((e) => e.id != item.id).toList();
    _save(list);
  }

  @override
  Widget build(BuildContext context) {
    final totalApproved = ExtraWorkStorageHelper.computeApprovedTotal(_items);

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text('${widget.client.clientName} • Extra Work', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.border), overflow: TextOverflow.ellipsis)),
          IconButton(icon: const Icon(Icons.add_circle, color: AppColors.alertRed), onPressed: () => _addOrEdit(), tooltip: 'Add Extra Work Item'),
        ],
      ),
      content: SizedBox(
        width: 450, height: 380,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFF3B82F6))),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Approved Extra Work Total:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E40AF))),
                  Text('₹${CalculatorUtils.formatIndianCurrency(totalApproved)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF1D4ED8))),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.border))
                  : _items.isEmpty
                      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.add_circle_outline, size: 48, color: Colors.black38), const SizedBox(height: 8), const Text('No extra work items added yet.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54))]))
                      : ListView.builder(itemCount: _items.length, itemBuilder: (ctx, idx) => ExtraWorkTile(item: _items[idx], onEdit: () => _addOrEdit(_items[idx]), onDelete: () => _delete(_items[idx]))),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('CLOSE', style: TextStyle(fontWeight: FontWeight.bold)))],
    );
  }
}
