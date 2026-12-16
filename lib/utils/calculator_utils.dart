import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/quotation.dart';

class CalculatorUtils {
  static String formatNumber(double number, {int decimalDigits = 2}) {
    if (number == number.toInt()) {
      return number.toInt().toString();
    }
    return number.toStringAsFixed(decimalDigits);
  }

  static String formatIndianCurrency(double amount) {
    if (!amount.isFinite) return '0.00';
    final format = NumberFormat.currency(
      locale: 'en_IN',
      symbol: '',
      decimalDigits: 2,
    );
    return format.format(amount).trim();
  }

  static String getAreaUnitLabel(String unit) {
    final u = unit.trim().toLowerCase();
    switch (u) {
      case 'sqft':
      case 'ft':
      case 'feet':
        return 'SqFt';
      case 'sqm':
      case 'meter':
      case 'meters':
      case 'm':
        return 'm²';
      case 'inch':
      case 'inches':
      case 'in':
        return 'SqIn';
      case 'cm':
        return 'Sq cm';
      default:
        return 'SqFt';
    }
  }

  static double getNormalizedAreaSqFt(dynamic item) {
    final double rawArea = (item.area ?? 0.0).toDouble();
    if (rawArea <= 0.0) return 0.0;
    return double.parse(rawArea.toStringAsFixed(2));
  }

  static String formatAreaDisplay(double areaSqFt, String unit) {
    final u = unit.trim().toLowerCase();
    final isMetric = u.contains('meter') || u == 'm' || u == 'sqm' || u == 'cm' || u == 'mm';
    if (isMetric) {
      final areaM2 = areaSqFt / 10.7639104;
      return '${formatNumber(areaM2)} m² (${formatNumber(areaSqFt)} SQFT)';
    }
    return '${formatNumber(areaSqFt)} SQFT';
  }

  static String sanitizeBrandName(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final parts = raw.split('•').map((p) => p.trim()).where((p) => p.isNotEmpty).toSet().toList();
    return parts.join(' • ');
  }

  static String normalizePhone(String? rawPhone) {
    if (rawPhone == null || rawPhone.trim().isEmpty) return '';
    String digits = rawPhone.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length > 10 && digits.startsWith('0')) {
      digits = digits.replaceFirst(RegExp(r'^0+'), '');
    }
    if (digits.length > 10) {
      digits = digits.substring(digits.length - 10);
    }
    return digits;
  }
}

class PcmBackendResult {
  final double mainAreaSqFt;
  final double mainAmount;
  final double centerAreaSqFt;
  final double centerAmount;
  final double coveAreaSqFt;
  final double coveAmount;
  final double totalAreaSqFt;
  final double grandTotalAmount;

  const PcmBackendResult({
    required this.mainAreaSqFt,
    required this.mainAmount,
    required this.centerAreaSqFt,
    required this.centerAmount,
    required this.coveAreaSqFt,
    required this.coveAmount,
    required this.totalAreaSqFt,
    required this.grandTotalAmount,
  });

  static PcmBackendResult compute({
    required List<QuotationItem> items,
    required double rate,
    required bool includeWastage,
  }) {
    double mainSqFt = 0;
    double mainAmount = 0;
    double centerSqFt = 0;
    double centerAmount = 0;
    double coveSqFt = 0;
    double coveAmount = 0;

    for (final item in items) {
      if (item.isHidden) continue;
      final area = CalculatorUtils.getNormalizedAreaSqFt(item);
      final amt = item.amount > 0 ? item.amount : (area * item.rate);
      final dName = item.designName.toLowerCase();
      if (dName.contains('cove')) {
        coveSqFt += area;
        coveAmount += amt;
      } else if (dName.contains('center') || dName.contains('square') || dName.contains('round')) {
        centerSqFt += area;
        centerAmount += amt;
      } else {
        mainSqFt += area;
        mainAmount += amt;
      }
    }

    final double totalSqFt = mainSqFt + centerSqFt + coveSqFt;
    final double grandTotal = mainAmount + centerAmount + coveAmount;

    return PcmBackendResult(
      mainAreaSqFt: mainSqFt,
      mainAmount: mainAmount,
      centerAreaSqFt: centerSqFt,
      centerAmount: centerAmount,
      coveAreaSqFt: coveSqFt,
      coveAmount: coveAmount,
      totalAreaSqFt: totalSqFt,
      grandTotalAmount: grandTotal,
    );
  }
}

class OptionCardTheme {
  final Color borderColor;
  final Color softBgColor;
  final Color accentTextColor;

  const OptionCardTheme({
    required this.borderColor,
    required this.softBgColor,
    required this.accentTextColor,
  });

  static const greenCenter = OptionCardTheme(
    borderColor: Color(0xFF16A34A),
    softBgColor: Color(0xFFF0FDF4),
    accentTextColor: Color(0xFF15803D),
  );

  static const purpleCove = OptionCardTheme(
    borderColor: Color(0xFF9333EA),
    softBgColor: Color(0xFFFAF5FF),
    accentTextColor: Color(0xFF7E22CE),
  );
}

Widget buildSharedOptionHeaderCard({
  required String title,
  required OptionCardTheme theme,
  required VoidCallback onAddTap,
  required VoidCallback onDeleteTap,
  required bool isActive,
  required String subtitle,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: theme.softBgColor,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: theme.borderColor, width: 1.5),
    ),
    child: Row(
      children: [
        Icon(isActive ? Icons.check_circle : Icons.radio_button_unchecked, color: theme.accentTextColor, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: theme.accentTextColor, fontWeight: FontWeight.w900, fontSize: 13)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: Colors.black54, fontSize: 11)),
            ],
          ),
        ),
        IconButton(
          icon: Icon(isActive ? Icons.delete_outline : Icons.add_circle_outline, color: theme.accentTextColor),
          onPressed: isActive ? onDeleteTap : onAddTap,
          tooltip: isActive ? 'Remove Section' : 'Add Section',
        ),
      ],
    ),
  );
}
