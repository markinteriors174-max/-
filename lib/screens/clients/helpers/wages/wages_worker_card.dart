import 'package:flutter/material.dart';
import '../../../../services/upi_payment_launcher.dart';
import '../../../../utils/calculator_utils.dart';
import 'wages_models.dart';

class WagesWorkerCard extends StatelessWidget {
  final RosterWorker worker;
  final SiteWageEntry? entry;
  final TextEditingController wageController;
  final TextEditingController advController;
  final void Function(double wage, double adv) onChanged;
  final VoidCallback onDelete;

  const WagesWorkerCard({
    super.key,
    required this.worker,
    required this.entry,
    required this.wageController,
    required this.advController,
    required this.onChanged,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final double wageVal = double.tryParse(wageController.text.trim()) ?? 0.0;
    final double advVal = double.tryParse(advController.text.trim()) ?? 0.0;
    final double netVal = (wageVal - advVal).clamp(0, double.infinity);
    final bool isFullyPaid = wageVal > 0 && advVal >= wageVal;

    Widget badge = const SizedBox.shrink();
    if (wageVal > 0 || advVal > 0) {
      if (netVal <= 0 && wageVal > 0) {
        badge = Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5), decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFF86EFAC))), child: const Text('PAID (കൊടുത്തു)', style: TextStyle(color: Color(0xFF15803D), fontSize: 8, fontWeight: FontWeight.w900)));
      } else if (advVal > 0 && netVal > 0) {
        badge = Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5), decoration: BoxDecoration(color: const Color(0xFFFEF3C7), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFFDE68A))), child: Text('PARTIAL (ബാക്കി: ₹${CalculatorUtils.formatIndianCurrency(netVal)})', style: const TextStyle(color: Color(0xFFB45309), fontSize: 8, fontWeight: FontWeight.w900)));
      } else {
        badge = Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5), decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0xFFFCA5A5))), child: const Text('UNPAID (കൊടുത്തില്ല)', style: TextStyle(color: Color(0xFFB91C1C), fontSize: 8, fontWeight: FontWeight.w900)));
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Row(children: [Container(width: 26, height: 26, decoration: BoxDecoration(color: const Color(0xFFEFF6FF), shape: BoxShape.circle, border: Border.all(color: const Color(0xFFBFDBFE))), child: Center(child: Text(worker.name.substring(0, 1), style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1D4ED8), fontSize: 12)))), const SizedBox(width: 6), Text(worker.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: Color(0xFF0F172A))), const SizedBox(width: 6), badge]), IconButton(icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 18), onPressed: onDelete, constraints: const BoxConstraints(), padding: EdgeInsets.zero)]),
          const SizedBox(height: 8),
          Row(children: [Expanded(child: SizedBox(height: 34, child: TextField(controller: wageController, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 12.5), decoration: InputDecoration(labelText: 'Wage (കൂലി ₹)', labelStyle: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B)), prefixText: '₹ ', prefixStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11), contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), isDense: true, filled: true, fillColor: const Color(0xFFF8FAFC), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.6))), onChanged: (val) => onChanged(double.tryParse(val.trim()) ?? 0.0, double.tryParse(advController.text.trim()) ?? 0.0)))), const SizedBox(width: 6), Expanded(child: SizedBox(height: 34, child: TextField(controller: advController, keyboardType: const TextInputType.numberWithOptions(decimal: true), style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 12.5), decoration: InputDecoration(labelText: 'Paid / Adv (കൊടുത്തത് ₹)', labelStyle: const TextStyle(fontSize: 9.5, color: Color(0xFF64748B)), prefixText: '₹ ', prefixStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11), contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), isDense: true, filled: true, fillColor: const Color(0xFFF8FAFC), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFCBD5E1))), focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.6))), onChanged: (val) => onChanged(double.tryParse(wageController.text.trim()) ?? 0.0, double.tryParse(val.trim()) ?? 0.0))))]),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                InkWell(onTap: () { final newAdv = isFullyPaid ? 0.0 : wageVal; advController.text = newAdv > 0 ? (newAdv % 1 == 0 ? newAdv.toInt().toString() : newAdv.toString()) : ''; onChanged(wageVal, newAdv); }, borderRadius: BorderRadius.circular(6), child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5), decoration: BoxDecoration(color: isFullyPaid ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(6), border: Border.all(color: isFullyPaid ? const Color(0xFF86EFAC) : const Color(0xFFCBD5E1))), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(isFullyPaid ? Icons.check_circle_rounded : Icons.payment_rounded, size: 11, color: isFullyPaid ? const Color(0xFF15803D) : const Color(0xFF475569)), const SizedBox(width: 3), Text(isFullyPaid ? 'FULL PAID ✓' : 'QUICK PAY', style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w900, color: isFullyPaid ? const Color(0xFF15803D) : const Color(0xFF475569)))]))),
                const SizedBox(width: 6),
                InkWell(onTap: () => UpiPaymentLauncher.launchGPay(context: context, name: worker.name, phone: '', amount: netVal > 0 ? netVal : wageVal), child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5), decoration: BoxDecoration(color: const Color(0xFF15803D), borderRadius: BorderRadius.circular(6)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.payment, size: 11, color: Colors.white), SizedBox(width: 3), Text('GPay', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900))]))),
              ]),
              Text('Balance: ₹${CalculatorUtils.formatIndianCurrency(netVal)}', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: netVal > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A))),
            ],
          ),
        ],
      ),
    );
  }
}
