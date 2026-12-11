import 'package:flutter/material.dart';
import 'ceiling_board_brands.dart';
import 'channel_brands.dart';

class BrandPickerItemTile extends StatelessWidget {
  final String brand;
  final int index;
  final bool isCurrent;
  final bool isChannel;
  final VoidCallback onSelect;
  final ValueChanged<String> onEdited;

  const BrandPickerItemTile({
    super.key,
    required this.brand,
    required this.index,
    required this.isCurrent,
    required this.isChannel,
    required this.onSelect,
    required this.onEdited,
  });

  Future<void> _showEditDialog(BuildContext context) async {
    final editCtrl = TextEditingController(text: brand);
    final res = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Edit ${isChannel ? "Channel" : "Board"} Brand', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        content: TextField(controller: editCtrl, autofocus: true, decoration: const InputDecoration(labelText: 'Brand Name', border: OutlineInputBorder())),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.white),
            onPressed: () { if (editCtrl.text.trim().isNotEmpty) Navigator.pop(c, editCtrl.text.trim()); },
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
    if (res != null && res.isNotEmpty) onEdited(res);
  }

  @override
  Widget build(BuildContext context) {
    final color = isChannel ? ChannelBrands.getBrandColor(brand, index) : CeilingBoardBrands.getBrandColor(brand, index);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isCurrent ? 0.22 : 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: isCurrent ? 1.0 : 0.75), width: isCurrent ? 1.8 : 1.5),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onSelect,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(children: [
              Container(
                width: 30, height: 30,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.9), width: 1.3)),
                child: Icon(isChannel ? Icons.architecture_outlined : Icons.layers_outlined, size: 16, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(brand, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w700, color: color))),
              IconButton(
                icon: Icon(Icons.edit_outlined, color: color.withValues(alpha: 0.8), size: 18),
                tooltip: 'Edit Brand Name',
                constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
                padding: EdgeInsets.zero,
                onPressed: () => _showEditDialog(context),
              ),
              const SizedBox(width: 4),
              if (isCurrent)
                Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: color, shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 13))
              else
                Icon(Icons.chevron_right, color: color.withValues(alpha: 0.7), size: 18),
            ]),
          ),
        ),
      ),
    );
  }
}
