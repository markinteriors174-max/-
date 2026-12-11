import 'package:flutter/material.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/calculator_utils.dart';
import '../../../utils/pcm_math_engine.dart';
import 'gallery_room_design_line.dart';
import 'gallery_room_target.dart';

class GalleryRoomDesignEditorDialog extends StatefulWidget {
  final Client? client;
  final String roomName;
  final double width, length, initialRate, initialAmount;
  final String unitLabel;
  final List<GalleryRoomDesignLine> initialDesigns;
  final int? itemIndex;

  const GalleryRoomDesignEditorDialog({
    super.key, this.client, required this.roomName, required this.width, required this.length,
    required this.unitLabel, this.initialRate = 0, required this.initialAmount, this.initialDesigns = const [], this.itemIndex,
  });

  @override
  State<GalleryRoomDesignEditorDialog> createState() => _GalleryRoomDesignEditorDialogState();
}

class _GalleryRoomDesignEditorDialogState extends State<GalleryRoomDesignEditorDialog> {
  static const List<String> _presets = ['Plain Ceiling', 'Cove Design', 'Center Design'];
  late final Set<String> _selected;
  late final TextEditingController _rateCtrl, _amountCtrl;
  final TextEditingController _customCtrl = TextEditingController();
  late final Map<String, GalleryRoomDesignLine> _detailsByLabel;

  @override
  void initState() {
    super.initState();
    _detailsByLabel = {for (final d in widget.initialDesigns) d.label: d};
    _selected = widget.initialDesigns.isNotEmpty ? widget.initialDesigns.map((d) => d.label).toSet() : {'Plain Ceiling'};
    _rateCtrl = TextEditingController(text: widget.initialRate > 0 ? widget.initialRate.toStringAsFixed(0) : '');
    _amountCtrl = TextEditingController(text: widget.initialAmount > 0 ? widget.initialAmount.toStringAsFixed(0) : '');
  }

  @override
  void dispose() { _rateCtrl.dispose(); _amountCtrl.dispose(); _customCtrl.dispose(); super.dispose(); }

  void _recalcFromRate() {
    final r = double.tryParse(_rateCtrl.text.trim()) ?? 0;
    if (r > 0 && widget.width > 0 && widget.length > 0) {
      final unitName = widget.unitLabel.toLowerCase().contains('ft') ? 'Feet' : 'Meter';
      final sqft = PcmMathEngine.calculateAreaSqFt(length: widget.length, width: widget.width, quantity: 1, unit: unitName);
      _amountCtrl.text = (sqft * r).toStringAsFixed(0);
    }
    setState(() {});
  }

  void _submit() {
    final rate = double.tryParse(_rateCtrl.text.trim()) ?? widget.initialRate;
    final amt = double.tryParse(_amountCtrl.text.trim()) ?? widget.initialAmount;
    final lines = _selected.map((lbl) => _detailsByLabel[lbl] ?? GalleryRoomDesignLine(label: lbl, rate: rate)).toList();
    Navigator.pop(context, GalleryRoomTarget(client: widget.client, roomName: widget.roomName, width: widget.width, length: widget.length, unitLabel: widget.unitLabel, rate: rate, amount: amt, itemIndex: widget.itemIndex, designs: lines));
  }

  @override
  Widget build(BuildContext context) {
    final allLabels = <String>{..._presets, ..._detailsByLabel.keys, ..._selected}.toList();
    final amtPreview = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    return AlertDialog(
      title: Text('${widget.roomName} • Designs', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
      content: SingleChildScrollView(child: SizedBox(width: 340, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Include ceiling works/designs on photo:', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.black54)),
        ...allLabels.map((lbl) => CheckboxListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text(lbl, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)), subtitle: (_detailsByLabel[lbl]?.detail ?? '').isNotEmpty ? Text(_detailsByLabel[lbl]!.detail, style: const TextStyle(fontSize: 11)) : null, value: _selected.contains(lbl), onChanged: (v) => setState(() => v == true ? _selected.add(lbl) : _selected.remove(lbl)))),
        Row(children: [
          Expanded(child: TextField(controller: _customCtrl, decoration: const InputDecoration(hintText: 'Add design (e.g. Louvers)', isDense: true, border: OutlineInputBorder()))),
          const SizedBox(width: 6),
          IconButton(icon: const Icon(Icons.add_circle, color: AppColors.primaryButton), onPressed: () { final t = _customCtrl.text.trim(); if (t.isNotEmpty) setState(() { _selected.add(t); _detailsByLabel.putIfAbsent(t, () => GalleryRoomDesignLine(label: t)); _customCtrl.clear(); }); }),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: TextField(controller: _rateCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => _recalcFromRate(), decoration: const InputDecoration(labelText: 'Rate (₹)', border: OutlineInputBorder(), isDense: true))),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: TextField(controller: _amountCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: 'Total Amount (₹)', border: const OutlineInputBorder(), isDense: true, suffixText: amtPreview > 0 ? '₹${CalculatorUtils.formatIndianCurrency(amtPreview)}' : null))),
        ]),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white), onPressed: _submit, child: const Text('ATTACH PHOTO')),
      ],
    );
  }
}
