import 'package:flutter/material.dart';
import '../../../../models/client_model.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/calculator_utils.dart';
import '../../helpers/materials/site_material_item.dart';
import '../../helpers/materials/site_materials_storage_helper.dart';
import 'site_material_form_dialog.dart';
import 'site_material_tile.dart';

class SiteMaterialsDialog extends StatefulWidget {
  final Client client;

  const SiteMaterialsDialog({super.key, required this.client});

  static Future<void> show(BuildContext context, {required Client client}) {
    return showDialog(context: context, builder: (ctx) => SiteMaterialsDialog(client: client));
  }

  @override
  State<SiteMaterialsDialog> createState() => _SiteMaterialsDialogState();
}

class _SiteMaterialsDialogState extends State<SiteMaterialsDialog> {
  List<SiteMaterialItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await SiteMaterialsStorageHelper.loadMaterials(widget.client.unitNumber);
    if (mounted) setState(() { _items = list; _loading = false; });
  }

  Future<void> _save(List<SiteMaterialItem> updated) async {
    setState(() => _items = updated);
    await SiteMaterialsStorageHelper.saveMaterials(widget.client.unitNumber, updated);
  }

  void _addOrEdit([SiteMaterialItem? item]) {
    SiteMaterialFormDialog.show(context, initialItem: item, onSave: (savedItem) {
      final list = List<SiteMaterialItem>.from(_items);
      final idx = list.indexWhere((e) => e.id == savedItem.id);
      if (idx >= 0) { list[idx] = savedItem; } else { list.add(savedItem); }
      _save(list);
    });
  }

  void _delete(SiteMaterialItem item) {
    final list = _items.where((e) => e.id != item.id).toList();
    _save(list);
  }

  @override
  Widget build(BuildContext context) {
    final double totalMaterialsCost = _items.fold(0.0, (s, i) => s + i.totalCost);

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text('${widget.client.clientName} • Materials (${_items.length})', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.border), overflow: TextOverflow.ellipsis)),
          IconButton(icon: const Icon(Icons.add_circle, color: AppColors.alertRed), onPressed: () => _addOrEdit(), tooltip: 'Add Material Entry'),
        ],
      ),
      content: SizedBox(
        width: 450, height: 410,
        child: Column(
          children: [
            if (totalMaterialsCost > 0)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TOTAL MATERIALS COST (ആകെ വില):', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10.5)),
                    Text('₹ ${CalculatorUtils.formatIndianCurrency(totalMaterialsCost)}', style: const TextStyle(color: Color(0xFF38BDF8), fontWeight: FontWeight.w900, fontSize: 13)),
                  ],
                ),
              ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.border))
                  : _items.isEmpty
                      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.inventory_2_outlined, size: 48, color: Colors.black38),
                          const SizedBox(height: 8),
                          const Text('No material records found.', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white), onPressed: () => _addOrEdit(), icon: const Icon(Icons.add, size: 16), label: const Text('ADD MATERIAL ITEM')),
                        ]))
                      : ListView.builder(itemCount: _items.length, itemBuilder: (ctx, idx) => SiteMaterialTile(item: _items[idx], onEdit: () => _addOrEdit(_items[idx]), onDelete: () => _delete(_items[idx]))),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('CLOSE', style: TextStyle(fontWeight: FontWeight.bold)))],
    );
  }
}
