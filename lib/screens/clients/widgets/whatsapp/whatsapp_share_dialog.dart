import 'package:flutter/material.dart';
import '../../../../models/client_model.dart';
import '../../../../theme/app_theme.dart';
import '../../helpers/whatsapp/whatsapp_template_helper.dart';
import 'whatsapp_message_preview_box.dart';

class WhatsappShareDialog extends StatefulWidget {
  final Client client;
  final double extraWorkTotal;

  const WhatsappShareDialog({super.key, required this.client, this.extraWorkTotal = 0.0});

  static Future<void> show(BuildContext context, {required Client client, double extraWorkTotal = 0.0}) {
    return showDialog(context: context, builder: (ctx) => WhatsappShareDialog(client: client, extraWorkTotal: extraWorkTotal));
  }

  @override
  State<WhatsappShareDialog> createState() => _WhatsappShareDialogState();
}

class _WhatsappShareDialogState extends State<WhatsappShareDialog> {
  int _selectedTemplateIndex = 1;
  final _customNoteCtrl = TextEditingController(text: 'Site work progressing smoothly as per schedule.');

  @override
  void dispose() {
    _customNoteCtrl.dispose();
    super.dispose();
  }

  String _generateMessage() {
    switch (_selectedTemplateIndex) {
      case 0: return WhatsappTemplateHelper.buildScheduleMessage(widget.client);
      case 1: return WhatsappTemplateHelper.buildPaymentReminderMessage(widget.client, extraWorkTotal: widget.extraWorkTotal);
      case 2: default: return WhatsappTemplateHelper.buildSiteUpdateMessage(widget.client, _customNoteCtrl.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.chat, color: Color(0xFF25D366), size: 24),
          const SizedBox(width: 8),
          Expanded(child: Text('${widget.client.clientName} • WhatsApp Alert', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.border), overflow: TextOverflow.ellipsis)),
        ],
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  ChoiceChip(label: const Text('Payment', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), selected: _selectedTemplateIndex == 1, selectedColor: const Color(0xFF25D366), onSelected: (_) => setState(() => _selectedTemplateIndex = 1)),
                  const SizedBox(width: 6),
                  ChoiceChip(label: const Text('Schedule', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), selected: _selectedTemplateIndex == 0, selectedColor: const Color(0xFF25D366), onSelected: (_) => setState(() => _selectedTemplateIndex = 0)),
                  const SizedBox(width: 6),
                  ChoiceChip(label: const Text('Work Update', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), selected: _selectedTemplateIndex == 2, selectedColor: const Color(0xFF25D366), onSelected: (_) => setState(() => _selectedTemplateIndex = 2)),
                ],
              ),
              const SizedBox(height: 10),
              if (_selectedTemplateIndex == 2) ...[
                TextField(
                  controller: _customNoteCtrl,
                  onChanged: (_) => setState(() {}),
                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 12),
                  decoration: InputDecoration(labelText: 'Custom Work Note', labelStyle: const TextStyle(color: AppColors.labelColor, fontWeight: FontWeight.bold, fontSize: 11), filled: true, fillColor: Colors.grey.shade50, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                ),
                const SizedBox(height: 10),
              ],
              WhatsappMessagePreviewBox(messagePreview: _generateMessage()),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF25D366), foregroundColor: Colors.white),
          onPressed: () {
            Navigator.pop(context);
            WhatsappTemplateHelper.launchWhatsApp(context, widget.client.phoneNumber, _generateMessage());
          },
          icon: const Icon(Icons.send, size: 16),
          label: const Text('SEND WHATSAPP', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
