import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../models/quotation.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import 'gallery_photo_item.dart';
import 'gallery_room_design_editor_dialog.dart';
import 'gallery_room_design_line.dart';
import 'gallery_room_grouping_helper.dart';
import 'gallery_room_picker_dialog.dart';
import 'gallery_room_target.dart';
import 'gallery_site_link_service.dart';
export 'gallery_room_target.dart';

class GalleryRoomEntryPicker extends StatefulWidget {
  final Client client;
  final GalleryPhotoItem photo;
  const GalleryRoomEntryPicker({super.key, required this.client, required this.photo});

  @override
  State<GalleryRoomEntryPicker> createState() => _GalleryRoomEntryPickerState();
}

class _GalleryRoomEntryPickerState extends State<GalleryRoomEntryPicker> {
  Quotation? _quotation;
  bool _loading = true;
  final Set<int> _checked = {};

  @override
  void initState() {
    super.initState();
    GallerySiteLinkService.loadClientQuotation(widget.client).then((q) {
      if (mounted) setState(() { _quotation = q; _loading = false; });
    });
  }

  Future<void> _editAndAttach(GroupedRoomWork g) async {
    final res = await showDialog<GalleryRoomTarget>(context: context, builder: (_) => GalleryRoomDesignEditorDialog(client: widget.client, roomName: g.roomTitle, width: g.width, length: g.length, unitLabel: g.unitLabel, initialRate: g.rate, initialAmount: g.totalAmount, initialDesigns: g.designs, itemIndex: g.firstIndex));
    if (res != null && mounted) Navigator.pop(context, res);
  }

  Future<void> _pickCustomRoom() async {
    final chosen = await showDialog<String>(context: context, builder: (_) => GalleryRoomPickerDialog(selectedRoom: widget.photo.roomName.isNotEmpty ? widget.photo.roomName : 'Living Room'));
    if (chosen == null || !mounted) return;
    final res = await showDialog<GalleryRoomTarget>(context: context, builder: (_) => GalleryRoomDesignEditorDialog(client: widget.client, roomName: chosen, width: widget.photo.widthM ?? 0, length: widget.photo.lengthM ?? 0, unitLabel: 'm', initialRate: 0, initialAmount: 0));
    if (res != null && mounted) Navigator.pop(context, res);
  }

  void _attachCombined(List<GroupedRoomWork> groups) {
    final chosen = _checked.map((i) => groups[i]).toList();
    final first = chosen.first;
    Navigator.pop(context, GalleryRoomTarget(client: widget.client, roomName: chosen.map((g) => g.roomTitle).toSet().join(' + '), width: first.width, length: first.length, unitLabel: first.unitLabel, rate: first.rate, amount: chosen.fold(0.0, (s, g) => s + g.totalAmount), itemIndex: first.firstIndex, designs: GalleryRoomDesignLine.mergeAll(chosen.expand((g) => g.designs))));
  }

  @override
  Widget build(BuildContext context) {
    final groups = GroupedRoomWork.groupItems(_quotation?.items ?? const []);
    final selTotal = _checked.fold<double>(0, (s, i) => s + (i < groups.length ? groups[i].totalAmount : 0));
    return AlertDialog(
      title: Text('${widget.client.clientName} • Rooms', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
      content: SizedBox(width: 360, height: 360, child: _loading ? const Center(child: CircularProgressIndicator()) : Column(children: [
        if (groups.isEmpty)
          const Expanded(child: Center(child: Text('No saved room measurements found.\nPick a room name & designs below.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12.5))))
        else
          Expanded(child: ListView.separated(
            itemCount: groups.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final g = groups[i];
              final price = '₹${CalculatorUtils.formatIndianCurrency(g.totalAmount)}';
              final rateStr = g.rate > 0 ? ' • @₹${g.rate.toStringAsFixed(0)}' : '';
              return ListTile(
                dense: true,
                leading: Checkbox(value: _checked.contains(i), onChanged: (v) => setState(() => v == true ? _checked.add(i) : _checked.remove(i))),
                title: Text(g.roomTitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                subtitle: Text('${g.designsSummary} • ${g.width.toStringAsFixed(2)}×${g.length.toStringAsFixed(2)} ${g.unitLabel}$rateStr • $price', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w700, fontSize: 11)),
                trailing: IconButton(icon: const Icon(Icons.tune, size: 18, color: AppColors.border), tooltip: 'Edit Designs & Rate', onPressed: () => _editAndAttach(g)),
                onTap: () => Navigator.pop(context, GalleryRoomTarget(client: widget.client, roomName: g.roomTitle, width: g.width, length: g.length, unitLabel: g.unitLabel, rate: g.rate, amount: g.totalAmount, itemIndex: g.firstIndex, designs: g.designs)),
              );
            },
          )),
        const Divider(),
        ListTile(dense: true, leading: const Icon(Icons.add_circle_outline, color: AppColors.primaryButton), title: const Text('Pick / Add Room & Multi-Designs', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)), onTap: _pickCustomRoom),
      ])),
      actions: [
        if (_checked.isNotEmpty)
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF15803D), foregroundColor: Colors.white), onPressed: () => _attachCombined(groups), child: Text('ATTACH (${_checked.length}) • ₹${CalculatorUtils.formatIndianCurrency(selTotal)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900))),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
      ],
    );
  }
}
