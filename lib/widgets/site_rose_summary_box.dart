import 'package:flutter/material.dart';
import '../models/client_model.dart';
import '../utils/calculator_utils.dart';
import '../screens/clients/helpers/shop_debt_item.dart';
import '../screens/clients/helpers/shop_debt_storage_helper.dart';
import '../screens/clients/widgets/shop_debt_dialog.dart';

class SiteRoseSummaryBox extends StatefulWidget {
  final Client client;
  final VoidCallback onUpdated;

  const SiteRoseSummaryBox({super.key, required this.client, required this.onUpdated});

  @override
  State<SiteRoseSummaryBox> createState() => _SiteRoseSummaryBoxState();
}

class _SiteRoseSummaryBoxState extends State<SiteRoseSummaryBox> {
  ShopDebtSummaryData _data = ShopDebtSummaryData(items: [], vehicleCharge: 0.0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await ShopDebtStorageHelper.loadData(widget.client.unitNumber);
    if (mounted) setState(() => _data = d);
  }

  @override
  void didUpdateWidget(SiteRoseSummaryBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.client.unitNumber != widget.client.unitNumber) {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final paid = _data.totalPaid > 0 ? _data.totalPaid : widget.client.advanceReceived;
    final balance = widget.client.balanceDue;
    final vehicle = _data.vehicleCharge;
    final shopDebts = _data.totalShopDebts;
    final combinedTotal = (shopDebts + vehicle) - paid;
    final remaining = combinedTotal > 0 ? combinedTotal : 0.0;

    return GestureDetector(
      onTap: () => ShopDebtDialog.show(context, widget.client, () {
        _load();
        widget.onUpdated();
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE4E6),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFF43F5E), width: 1.5),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(child: Text('ROSE BOX SUMMARY (കടയും വണ്ടി കൂലിയും)', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Color(0xFF9F1239)))),
                const SizedBox(width: 6),
                const Icon(Icons.edit_note, size: 14, color: Color(0xFFF43F5E)),
              ],
            ),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _item('കൊടുത്തത് / Paid', paid, const Color(0xFF16A34A)),
                _item('ബാലൻസ് / Balance', balance, balance > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A)),
                _item('ഇനി കൊടുക്കാനുള്ളത് / Remaining', remaining, const Color(0xFF9333EA)),
                _item('വണ്ടി കൂലി / Vehicle', vehicle, const Color(0xFF2563EB)),
              ],
            ),
            const Divider(height: 10, color: Color(0xFFFDA4AF)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(child: Text('ടോട്ടൽ സംഖ്യ / Total:', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Color(0xFF881337)))),
                const SizedBox(width: 6),
                Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: Text('₹${CalculatorUtils.formatIndianCurrency(remaining)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFFF43F5E))))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(String label, double val, Color color) {
    return Flexible(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(label, style: const TextStyle(fontSize: 7.5, fontWeight: FontWeight.bold, color: Color(0xFF881337))),
            ),
            const SizedBox(height: 1),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('₹${CalculatorUtils.formatIndianCurrency(val)}', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w900, color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
