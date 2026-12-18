import 'package:flutter/material.dart';
import '../../../../utils/calculator_utils.dart';
import '../../../../theme/app_theme.dart';
import 'action_button_item.dart';

class WorkspaceSection1Work extends StatelessWidget {
  final VoidCallback onOpenCalculator;
  final VoidCallback? onOpenExtraWork;
  final double extraWorkTotal;
  final VoidCallback onOpenSheetQuality;
  final VoidCallback onOpenQrHistory;

  const WorkspaceSection1Work({
    super.key,
    required this.onOpenCalculator,
    this.onOpenExtraWork,
    this.extraWorkTotal = 0.0,
    required this.onOpenSheetQuality,
    required this.onOpenQrHistory,
  });

  @override
  Widget build(BuildContext context) {
    final extraFmt = CalculatorUtils.formatIndianCurrency(extraWorkTotal).replaceAll('.00', '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Text(
            '1. WORK & ESTIMATE (വർക്കും എസ്റ്റിമേറ്റും)',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF1E293B), letterSpacing: 0.5),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionButtonItem(
              icon: Icons.calculate,
              label: 'OPEN CALCULATOR',
              voiceDesc: 'സൈറ്റിന്റെ അളവുകളും ക്വട്ടേഷനും കണക്കാക്കാൻ.',
              onTap: onOpenCalculator,
              bgColor: AppColors.alertRed,
              textColor: Colors.white,
            ),
            if (onOpenExtraWork != null)
              ActionButtonItem(
                icon: Icons.add_circle_outline,
                label: extraWorkTotal > 0 ? 'EXTRA WORK (₹$extraFmt)' : 'EXTRA WORK',
                voiceDesc: 'ക്വട്ടേഷന് ശേഷം പുതുതായി വരുന്ന എക്സ്ട്രാ വർക്കുകൾ ചേർക്കാൻ.',
                onTap: onOpenExtraWork!,
                bgColor: const Color(0xFFEA580C),
                textColor: Colors.white,
              ),
            ActionButtonItem(
              icon: Icons.layers_outlined,
              label: 'SHEET QUALITY',
              voiceDesc: 'ഷീറ്റിന്റെയും ചാനലിന്റെയും ബ്രാൻഡും ക്വാളിറ്റിയും തിരഞ്ഞെടുക്കാൻ.',
              onTap: onOpenSheetQuality,
              bgColor: const Color(0xFFC084FC),
              textColor: Colors.white,
            ),
            ActionButtonItem(
              icon: Icons.qr_code_2,
              label: 'QR HISTORY',
              voiceDesc: 'സൈറ്റിന്റെ ക്യുആർ കോഡും പഴയ ക്വട്ടേഷൻ ഹിസ്റ്ററിയും കാണാൻ.',
              onTap: onOpenQrHistory,
              bgColor: const Color(0xFFD97706),
              textColor: Colors.white,
            ),
          ],
        ),
      ],
    );
  }
}
