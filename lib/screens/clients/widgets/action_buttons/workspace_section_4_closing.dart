import 'package:flutter/material.dart';
import 'action_button_item.dart';

class WorkspaceSection4Closing extends StatelessWidget {
  final VoidCallback? onOpenWhatsApp;
  final VoidCallback onOpenChat;
  final VoidCallback onVoipCall;
  final VoidCallback? onOpenHandoverPdf;
  final VoidCallback? onToggleFinished;
  final bool isFinished;

  const WorkspaceSection4Closing({
    super.key,
    this.onOpenWhatsApp,
    required this.onOpenChat,
    required this.onVoipCall,
    this.onOpenHandoverPdf,
    this.onToggleFinished,
    this.isFinished = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Text(
            '4. COMMUNICATION & CLOSING (മെസ്സേജും ഫിനിഷിംഗും)',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF1E293B), letterSpacing: 0.5),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (onOpenWhatsApp != null)
              ActionButtonItem(
                icon: Icons.chat_outlined,
                label: 'WHATSAPP',
                voiceDesc: 'കസ്റ്റമർക്ക് വാട്സാപ്പിൽ മെസ്സേജും ബില്ലും അയക്കാൻ.',
                onTap: onOpenWhatsApp!,
                bgColor: const Color(0xFF25D366),
                textColor: Colors.white,
              ),
            ActionButtonItem(
              icon: Icons.forum,
              label: 'CHAT',
              voiceDesc: 'ആപ്പിനുള്ളിലെ ചാറ്റ് തുറക്കാൻ.',
              onTap: onOpenChat,
              bgColor: const Color(0xFF16A34A),
              textColor: Colors.white,
            ),
            ActionButtonItem(
              icon: Icons.phone,
              label: 'VOIP CALL',
              voiceDesc: 'കസ്റ്റമറെ ആപ്പിലൂടെ നേരിട്ട് വിളിക്കാൻ.',
              onTap: onVoipCall,
              bgColor: const Color(0xFF1976D2),
              textColor: Colors.white,
            ),
            if (onOpenHandoverPdf != null)
              ActionButtonItem(
                icon: Icons.verified_outlined,
                label: 'HANDOVER PDF',
                voiceDesc: 'വർക്ക് കഴിഞ്ഞതിന്റെ ഹാൻഡ്ഓവർ വാറന്റി പിഡിഎഫ് ഉണ്ടാക്കാൻ.',
                onTap: onOpenHandoverPdf!,
                bgColor: const Color(0xFF059669),
                textColor: Colors.white,
              ),
            if (onToggleFinished != null)
              ActionButtonItem(
                icon: isFinished ? Icons.folder_open : Icons.check_circle_outline,
                label: isFinished ? 'SITE FOLDER' : 'FINISHING',
                voiceDesc: 'സൈറ്റ് പണി പൂർത്തിയായി എന്ന് രേഖപ്പെടുത്താൻ.',
                onTap: onToggleFinished!,
                bgColor: isFinished ? const Color(0xFF4338CA) : const Color(0xFF0F766E),
                textColor: Colors.white,
              ),
          ],
        ),
      ],
    );
  }
}
