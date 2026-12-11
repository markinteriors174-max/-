import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/pcm_math_engine.dart';
import 'gallery_catalog_options.dart';
import 'gallery_room_picker_dialog.dart';
import 'gallery_storage_helper.dart';

class GalleryUploadDialog extends StatefulWidget {
  final String? initialRoomName;
  const GalleryUploadDialog({super.key, this.initialRoomName});

  @override
  State<GalleryUploadDialog> createState() => _GalleryUploadDialogState();
}

class _GalleryUploadDialogState extends State<GalleryUploadDialog> {
  final _widthCtrl = TextEditingController(text: '4.0');
  final _lengthCtrl = TextEditingController(text: '3.0');
  final _rateCtrl = TextEditingController();
  late String _roomName;
  late String _boardName;
  Uint8List? _pickedBytes;
  String? _pickedName;
  String? _errorMsg;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _roomName = (widget.initialRoomName ?? '').isNotEmpty ? widget.initialRoomName! : GalleryCatalogOptions.roomNames.first;
    _boardName = GalleryCatalogOptions.boardNames.first;
  }

  @override
  void dispose() { _widthCtrl.dispose(); _lengthCtrl.dispose(); _rateCtrl.dispose(); super.dispose(); }

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 960, maxHeight: 960, imageQuality: 65);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) setState(() { _pickedBytes = bytes; _pickedName = file.name; _errorMsg = null; });
    } catch (_) {}
  }

  Future<void> _chooseRoom() async {
    final chosen = await showDialog<String>(context: context, builder: (_) => GalleryRoomPickerDialog(selectedRoom: _roomName));
    if (chosen != null && mounted) setState(() => _roomName = chosen);
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_pickedBytes == null || _pickedBytes!.isEmpty) {
      setState(() => _errorMsg = 'Please pick a photo before uploading.');
      return;
    }
    setState(() { _saving = true; _errorMsg = null; });
    final w = (double.tryParse(_widthCtrl.text.trim()) ?? 0.0) > 0 ? double.parse(_widthCtrl.text.trim()) : 4.0;
    final l = (double.tryParse(_lengthCtrl.text.trim()) ?? 0.0) > 0 ? double.parse(_lengthCtrl.text.trim()) : 3.0;
    final rate = double.tryParse(_rateCtrl.text.trim()) ?? 0.0;
    final amount = rate > 0 ? PcmMathEngine.calculateAmount(areaSqFt: PcmMathEngine.calculateAreaSqFt(length: l, width: w, quantity: 1, unit: 'Meter'), rate: rate) : 0.0;
    await GalleryStorageHelper.saveUpload(roomName: _roomName, widthM: w, lengthM: l, boardName: _boardName, imageBytes: _pickedBytes!, rate: rate, amount: amount);
    if (mounted) Navigator.pop(context, true);
  }

  InputDecoration _dec(String label, [IconData? suffix]) =>
      InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true, suffixIcon: suffix == null ? null : Icon(suffix));

  Widget _numField(String label, TextEditingController ctrl) => Expanded(
        child: TextField(controller: ctrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: _dec(label)),
      );

  @override
  Widget build(BuildContext context) {
    final boards = GalleryCatalogOptions.boardNames;
    return AlertDialog(
      title: const Text('Upload Gallery Photo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
      content: SingleChildScrollView(child: SizedBox(width: 340, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        OutlinedButton.icon(onPressed: _pickPhoto, icon: const Icon(Icons.add_a_photo_outlined), label: Text(_pickedName ?? 'Pick Photo from Gallery', maxLines: 1, overflow: TextOverflow.ellipsis)),
        if (_errorMsg != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(_errorMsg!, style: const TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.w600))),
        const SizedBox(height: 10),
        InkWell(onTap: _chooseRoom, child: InputDecorator(decoration: _dec('Room Name (150+ Rooms)', Icons.arrow_drop_down), child: Text(_roomName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)))),
        const SizedBox(height: 10),
        Row(children: [_numField('Width (m)', _widthCtrl), const SizedBox(width: 6), _numField('Length (m)', _lengthCtrl), const SizedBox(width: 6), _numField('Rate (₹)', _rateCtrl)]),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(initialValue: boards.contains(_boardName) ? _boardName : boards.first, isExpanded: true, decoration: _dec('Board Name'), items: boards.map((b) => DropdownMenuItem(value: b, child: Text(b, maxLines: 1, overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) { if (v != null) setState(() => _boardName = v); }),
      ]))),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('CANCEL')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white), onPressed: _saving ? null : _save, child: Text(_saving ? 'SAVING...' : 'UPLOAD')),
      ],
    );
  }
}
