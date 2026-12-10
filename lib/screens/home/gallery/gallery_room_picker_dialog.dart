import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';
import '../../calculator/helpers/room_selector_helper.dart';
import 'gallery_catalog_options.dart';

class GalleryRoomPickerDialog extends StatefulWidget {
  final String selectedRoom;
  const GalleryRoomPickerDialog({super.key, required this.selectedRoom});

  @override
  State<GalleryRoomPickerDialog> createState() => _GalleryRoomPickerDialogState();
}

class _GalleryRoomPickerDialogState extends State<GalleryRoomPickerDialog> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    GalleryCatalogOptions.loadCustomRooms().then((_) { if (mounted) setState(() {}); });
  }

  Future<void> _addAndSelect(String candidate) async {
    final added = await GalleryCatalogOptions.addCustomRoom(candidate);
    if (added != null && mounted) Navigator.pop(context, added);
  }

  Future<void> _promptNewRoom() async {
    final ctrl = TextEditingController(text: _query.trim());
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Room Name', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
        content: TextField(controller: ctrl, autofocus: true, decoration: const InputDecoration(hintText: 'e.g. Guest Lounge', border: OutlineInputBorder(), isDense: true)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white), onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('ADD')),
        ],
      ),
    );
    ctrl.dispose();
    if (res != null && res.trim().isNotEmpty) await _addAndSelect(res);
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim();
    final allRooms = GalleryCatalogOptions.roomNames;
    final rooms = allRooms.where((r) => r.toLowerCase().contains(q.toLowerCase())).toList();
    final exactMatch = q.isEmpty || allRooms.any((r) => r.toLowerCase() == q.toLowerCase());
    return AlertDialog(
      title: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(child: Text('Select Room (${allRooms.length})', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900))),
        TextButton.icon(onPressed: _promptNewRoom, icon: const Icon(Icons.add, size: 18), label: const Text('Add New')),
      ]),
      content: SizedBox(
        width: 340,
        height: 360,
        child: Column(children: [
          TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search or type new room...', isDense: true, border: OutlineInputBorder()), onChanged: (v) => setState(() => _query = v)),
          if (!exactMatch)
            ListTile(
              dense: true,
              leading: const Icon(Icons.add_circle, color: AppColors.primaryButton),
              title: Text('Add "$q"', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.border)),
              onTap: () => _addAndSelect(q),
            ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.builder(
              itemCount: rooms.length,
              itemBuilder: (_, i) {
                final r = rooms[i];
                final cat = GalleryCatalogOptions.categoryForRoom(r);
                final active = r == widget.selectedRoom;
                return ListTile(
                  dense: true,
                  leading: Icon(RoomSelectorHelper.getCategoryIcon(cat), color: active ? AppColors.primaryButton : Colors.brown, size: 20),
                  title: Text(r, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: active ? FontWeight.bold : FontWeight.w600, fontSize: 13)),
                  subtitle: Text(cat, style: const TextStyle(fontSize: 10.5, color: Colors.black54)),
                  trailing: active ? const Icon(Icons.check_circle, color: AppColors.primaryButton, size: 18) : null,
                  onTap: () => Navigator.pop(context, r),
                );
              },
            ),
          ),
        ]),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL'))],
    );
  }
}
