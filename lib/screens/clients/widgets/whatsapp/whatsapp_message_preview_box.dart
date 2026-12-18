import 'package:flutter/material.dart';

class WhatsappMessagePreviewBox extends StatelessWidget {
  final String messagePreview;

  const WhatsappMessagePreviewBox({super.key, required this.messagePreview});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF86EFAC)),
      ),
      child: SelectableText(
        messagePreview,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
      ),
    );
  }
}
