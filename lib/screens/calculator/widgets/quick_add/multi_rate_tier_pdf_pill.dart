import 'package:flutter/material.dart';

class MultiRateTierPdfPill extends StatelessWidget {
  final bool isPdfOn;
  final VoidCallback onToggle;

  const MultiRateTierPdfPill({
    super.key,
    required this.isPdfOn,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: isPdfOn ? const Color(0xFF059669) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isPdfOn ? const Color(0xFF047857) : const Color(0xFFCBD5E1),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isPdfOn ? Icons.check_circle_rounded : Icons.do_not_disturb_on_rounded,
                size: 16,
                color: isPdfOn ? Colors.white : const Color(0xFF64748B),
              ),
              const SizedBox(width: 4),
              Text(
                isPdfOn ? 'PDF ON' : 'PDF OFF',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: isPdfOn ? Colors.white : const Color(0xFF475569),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
