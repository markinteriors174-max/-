import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/pcm_math_engine.dart';
import '../../home/gallery/gallery_catalog_options.dart';
import '../../home/gallery/gallery_image_compressor.dart';
import '../../home/gallery/gallery_room_design_line.dart';
import '../../home/gallery/gallery_room_picker_dialog.dart';
import '../../home/gallery/gallery_site_link_service.dart';
import '../helpers/client_site_photo_entry.dart';

class SiteFolderAddItemDialog extends StatefulWidget {
  final Client client;
  final ClientSitePhotoEntry? existing;
  final String? initialRoomName;
  const SiteFolderAddItemDialog({super.key, required this.client, this.existing, this.initialRoomName});
  static Future<bool?> show(BuildContext context, {required Client client, ClientSitePhotoEntry? existing, String? initialRoomName}) => showDialog<bool>(context: context, builder: (_) => SiteFolderAddItemDialog(client: client, existing: existing, initialRoomName: initialRoomName));

  @override
  State<SiteFolderAddItemDialog> createState() => _SiteFolderAddItemDialogState();
}

class _SiteFolderAddItemDialogState extends State<SiteFolderAddItemDialog> {
  static const _presets = ['Plain Ceiling', 'Cove Design', 'Center Design'];
  late String _roomName, _unit;
  late final Set<String> _designs;
  late final TextEditingController _wCtrl, _lCtrl, _rateCtrl, _amtCtrl;
  String _photoSource = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _roomName = (ex?.roomName ?? '').isNotEmpty ? ex!.roomName : ((widget.initialRoomName ?? '').isNotEmpty ? widget.initialRoomName! : GalleryCatalogOptions.roomNames.first);
    _unit = (ex?.unitLabel.toLowerCase().contains('ft') ?? false) ? 'ft' : 'm';
    _designs = (ex?.designs ?? const []).isNotEmpty ? ex!.designs.map((d) => d.label).toSet() : {'Plain Ceiling'};
    _wCtrl = TextEditingController(text: (ex?.width ?? 0) > 0 ? ex!.width.toString() : '');
    _lCtrl = TextEditingController(text: (ex?.length ?? 0) > 0 ? ex!.length.toString() : '');
    _rateCtrl = TextEditingController(text: (ex?.rate ?? 0) > 0 ? ex!.rate.toStringAsFixed(0) : '');
    _amtCtrl = TextEditingController(text: (ex?.amount ?? 0) > 0 ? ex!.amount.toStringAsFixed(0) : '');
    _photoSource = ex?.source ?? '';
  }

  @override
  void dispose() { _wCtrl.dispose(); _lCtrl.dispose(); _rateCtrl.dispose(); _amtCtrl.dispose(); super.dispose(); }

  void _recalcFromInputs() {
    final w = double.tryParse(_wCtrl.text.trim()) ?? 0, l = double.tryParse(_lCtrl.text.trim()) ?? 0, r = double.tryParse(_rateCtrl.text.trim()) ?? 0;
    if (w > 0 && l > 0 && r > 0) {
      final sqft = PcmMathEngine.calculateAreaSqFt(length: l, width: w, quantity: 1, unit: _unit == 'ft' ? 'Feet' : 'Meter');
      _amtCtrl.text = (sqft * r).toStringAsFixed(0);
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final f = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 960, maxHeight: 960, imageQuality: 65);
      if (f == null) return;
      final uri = await GalleryImageCompressor.compressToDataUri(await f.readAsBytes());
      if (mounted) setState(() => _photoSource = uri);
    } catch (_) {}
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final w = double.tryParse(_wCtrl.text.trim()) ?? 0, l = double.tryParse(_lCtrl.text.trim()) ?? 0, r = double.tryParse(_rateCtrl.text.trim()) ?? 0, amt = double.tryParse(_amtCtrl.text.trim()) ?? 0;
    final lines = _designs.map((d) => GalleryRoomDesignLine(label: d, rate: r, detail: (w > 0 && l > 0) ? '${w.toStringAsFixed(2)}×${l.toStringAsFixed(2)} $_unit' : '')).toList();
    await GallerySiteLinkService.attachPhotoToSiteRoom(client: widget.client, rawSource: _photoSource, roomName: _roomName, width: w, length: l, unitLabel: _unit, rate: r, amount: amt, designs: lines, entryId: widget.existing?.entryId, boardName: widget.existing?.boardName ?? '');
    if (mounted) Navigator.pop(context, true);
  }

  Widget _numField(TextEditingController c, String label, {bool recalc = false}) => Expanded(child: TextField(controller: c, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: recalc ? (_) => _recalcFromInputs() : null, decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true)));

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Site Room / Work Item' : 'Edit Site Work Item', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
      content: SingleChildScrollView(child: SizedBox(width: 340, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        InkWell(onTap: () async { final r = await showDialog<String>(context: context, builder: (_) => GalleryRoomPickerDialog(selectedRoom: _roomName)); if (r != null && mounted) setState(() => _roomName = r); }, child: InputDecorator(decoration: const InputDecoration(labelText: 'Room Name', border: OutlineInputBorder(), isDense: true, suffixIcon: Icon(Icons.arrow_drop_down)), child: Text(_roomName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)))),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 4, children: _presets.map((p) => FilterChip(label: Text(p, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), selected: _designs.contains(p), onSelected: (v) => setState(() => v ? _designs.add(p) : _designs.remove(p)))).toList()),
        const SizedBox(height: 8),
        Row(children: [_numField(_wCtrl, 'Width ($_unit)', recalc: true), const SizedBox(width: 6), _numField(_lCtrl, 'Length ($_unit)', recalc: true), const SizedBox(width: 6), DropdownButton<String>(value: _unit, items: const ['m', 'ft'].map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(), onChanged: (v) { if (v != null) { setState(() => _unit = v); _recalcFromInputs(); } })]),
        const SizedBox(height: 8),
        Row(children: [_numField(_rateCtrl, 'Rate (₹)', recalc: true), const SizedBox(width: 6), _numField(_amtCtrl, 'Total Amount (₹)')]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: _pickPhoto, icon: Icon(_photoSource.isEmpty ? Icons.add_a_photo_outlined : Icons.check_circle_outline, size: 16), label: Text(_photoSource.isEmpty ? 'Attach Photo (Optional)' : 'Photo Attached • Replace', maxLines: 1, overflow: TextOverflow.ellipsis))),
          if (_photoSource.isNotEmpty) IconButton(icon: const Icon(Icons.close, size: 18, color: AppColors.alertRed), tooltip: 'Remove Photo', onPressed: () => setState(() => _photoSource = '')),
        ]),
      ]))),
      actions: [TextButton(onPressed: _saving ? null : () => Navigator.pop(context, false), child: const Text('CANCEL')), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white), onPressed: _saving ? null : _save, child: Text(_saving ? 'SAVING...' : 'SAVE ITEM'))],
    );
  }
}
