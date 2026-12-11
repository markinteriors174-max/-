import 'package:flutter/material.dart';
import '../../../theme/app_theme.dart';

class AdvanceStageEditorBar extends StatefulWidget {
  final double? initialCustomAdvance;
  final ValueChanged<double?> onApplyAdvance;

  const AdvanceStageEditorBar({super.key, this.initialCustomAdvance, required this.onApplyAdvance});

  @override
  State<AdvanceStageEditorBar> createState() => _AdvanceStageEditorBarState();
}

class _AdvanceStageEditorBarState extends State<AdvanceStageEditorBar> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: (widget.initialCustomAdvance != null && widget.initialCustomAdvance! > 0)
          ? widget.initialCustomAdvance!.toStringAsFixed(0)
          : '',
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.2))),
      ),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _ctrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Custom Advance (₹) — Auto 55% if blank',
              isDense: true,
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
          ),
        ),
        const SizedBox(width: 6),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.border, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
          onPressed: () {
            final parsed = double.tryParse(_ctrl.text.trim());
            widget.onApplyAdvance((parsed != null && parsed > 0) ? parsed : null);
          },
          child: const Text('APPLY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: () {
            _ctrl.clear();
            widget.onApplyAdvance(null);
          },
          child: const Text('55%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
        ),
      ]),
    );
  }
}
