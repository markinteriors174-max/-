import 'package:flutter/material.dart';
import '../../../../theme/app_theme.dart';
import '../../../../utils/calculator_utils.dart';
import '../../helpers/shop_debt_item.dart';

class ShopItemInputWidget extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController amountCtrl;
  final TextEditingController vehCtrl;
  final List<ShopDebtItem> items;
  final VoidCallback onAddShop;
  final ValueChanged<int> onDeleteShop;
  final ValueChanged<String> onChangedVehicle;

  const ShopItemInputWidget({
    super.key,
    required this.nameCtrl,
    required this.amountCtrl,
    required this.vehCtrl,
    required this.items,
    required this.onAddShop,
    required this.onDeleteShop,
    required this.onChangedVehicle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFCA5A5), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '1. കടയുടെ പേരും കട ആഡ് ചെയ്യലും (Shop Debt Setup)',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Color(0xFF991B1B)),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: nameCtrl,
                  decoration: AppStyles.inputDecoration('കടയുടെ പേര് (Shop Name)'),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: AppStyles.inputDecoration('കട ആഡ് / ₹'),
                ),
              ),
              const SizedBox(width: 6),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: onAddShop,
                child: const Text('+ ADD', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            '2. വണ്ടി കൂലി / Transport Charge (Distinct)',
            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900, color: Color(0xFF991B1B)),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: vehCtrl,
            keyboardType: TextInputType.number,
            onChanged: onChangedVehicle,
            decoration: AppStyles.inputDecoration('വണ്ടി കൂലി / Vehicle Charge ₹'),
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('കടകളുടെ ലിസ്റ്റ് (Shop Debts Added):', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF7F1D1D))),
            const SizedBox(height: 4),
            Container(
              constraints: const BoxConstraints(maxHeight: 110),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (ctx, idx) {
                  final it = items[idx];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 3),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${it.shopName.isEmpty ? "Shop Debt" : it.shopName}: ₹${CalculatorUtils.formatIndianCurrency(it.amount)} (${it.date})',
                            style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF991B1B)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => onDeleteShop(idx),
                          child: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
