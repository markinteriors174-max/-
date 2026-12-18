import 'package:flutter/material.dart';
import '../../../../services/site_button_voice_guide.dart';

class ActionButtonItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String voiceDesc;
  final VoidCallback onTap;
  final Color bgColor;
  final Color textColor;
  final Color? borderColor;

  const ActionButtonItem({
    super.key,
    required this.icon,
    required this.label,
    required this.voiceDesc,
    required this.onTap,
    required this.bgColor,
    required this.textColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBorder = borderColor ?? bgColor;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(10),
            child: Ink(
              padding: const EdgeInsets.only(left: 10, right: 30, top: 9, bottom: 9),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: effectiveBorder, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: bgColor.withValues(alpha: 0.25),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: textColor),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -4,
          right: -4,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                SiteButtonVoiceGuide.instance.speak(context, label, voiceDesc);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 1)),
                  ],
                ),
                child: const Icon(
                  Icons.volume_up_rounded,
                  size: 13,
                  color: Color(0xFFD97706),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
