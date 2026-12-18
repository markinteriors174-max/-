import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import 'action_button_item.dart';

class ActionButtonsPrimaryRow extends StatelessWidget {
  final bool hasPin;
  final bool isPinning;
  final VoidCallback onPinLocation;
  final VoidCallback onOpenCalculator;
  final VoidCallback onLiveUpdate;
  final VoidCallback onOpenChat;
  final VoidCallback? onOpenWhatsApp;
  final VoidCallback onVoipCall;

  const ActionButtonsPrimaryRow({
    super.key,
    required this.hasPin,
    required this.isPinning,
    required this.onPinLocation,
    required this.onOpenCalculator,
    required this.onLiveUpdate,
    required this.onOpenChat,
    this.onOpenWhatsApp,
    required this.onVoipCall,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ActionButtonItem(
          icon: Icons.pin_drop,
          label: isPinning ? 'PINNING GPS...' : (hasPin ? 'RE-PIN GPS' : 'PIN GPS'),
          onTap: isPinning ? () {} : onPinLocation,
          bgColor: Colors.white,
          textColor: AppColors.border,
          borderColor: AppColors.border,
        ),
        ActionButtonItem(
          icon: Icons.calculate,
          label: 'OPEN CALCULATOR',
          onTap: onOpenCalculator,
          bgColor: AppColors.alertRed,
          textColor: Colors.white,
        ),
        ActionButtonItem(
          icon: Icons.sync,
          label: 'LIVE UPDATE',
          onTap: onLiveUpdate,
          bgColor: Colors.amber.shade800,
          textColor: Colors.white,
        ),
        ActionButtonItem(
          icon: Icons.forum,
          label: 'CHAT',
          onTap: onOpenChat,
          bgColor: AppColors.resultGreen,
          textColor: Colors.white,
        ),
        if (onOpenWhatsApp != null)
          ActionButtonItem(
            icon: Icons.chat_outlined,
            label: 'WHATSAPP',
            onTap: onOpenWhatsApp!,
            bgColor: const Color(0xFF25D366),
            textColor: Colors.white,
          ),
        ActionButtonItem(
          icon: Icons.phone,
          label: 'VOIP CALL',
          onTap: onVoipCall,
          bgColor: const Color(0xFF1976D2),
          textColor: Colors.white,
        ),
      ],
    );
  }
}
