import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/client_model.dart';
import '../../../theme/app_theme.dart';
import '../helpers/shop_debt_item.dart';
import '../helpers/shop_debt_storage_helper.dart';
import 'shop_debt/shop_debt_summary_widget.dart';
import 'shop_debt/shop_item_input_widget.dart';
import 'shop_debt/shop_payment_input_widget.dart';

class ShopDebtDialog extends StatefulWidget {
  final Client client;
  final VoidCallback onUpdated;

  const ShopDebtDialog({super.key, required this.client, required this.onUpdated});

  static void show(BuildContext context, Client client, VoidCallback onUpdated) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ShopDebtDialog(client: client, onUpdated: onUpdated),
    );
  }

  @override
  State<ShopDebtDialog> createState() => _ShopDebtDialogState();
}

class _ShopDebtDialogState extends State<ShopDebtDialog> {
  final _shopNameCtrl = TextEditingController();
  final _shopAmountCtrl = TextEditingController();
  final _vehCtrl = TextEditingController();
  final _payAmtCtrl = TextEditingController();
  final _payDateCtrl = TextEditingController(text: DateFormat('dd-MM-yyyy').format(DateTime.now()));
  ShopDebtSummaryData _data = ShopDebtSummaryData(items: [], payments: [], vehicleCharge: 0.0);
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    ShopDebtStorageHelper.loadData(widget.client.unitNumber).then((d) {
      if (mounted) {
        setState(() {
          _data = d;
          _vehCtrl.text = d.vehicleCharge > 0 ? d.vehicleCharge.toStringAsFixed(0) : '';
          _loading = false;
        });
      }
    });
  }

  Future<void> _save() async {
    final v = double.tryParse(_vehCtrl.text.trim()) ?? _data.vehicleCharge;
    _data = ShopDebtSummaryData(
      items: _data.items,
      payments: _data.payments,
      vehicleCharge: v,
      totalBillAmount: _data.totalShopDebts,
    );
    await ShopDebtStorageHelper.saveData(widget.client.unitNumber, _data);
    widget.onUpdated();
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _shopAmountCtrl.dispose();
    _vehCtrl.dispose();
    _payAmtCtrl.dispose();
    _payDateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('SHOP DEBT & VEHICLE CHARGE (കടയും വണ്ടി കൂലിയും)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppColors.labelColor)),
                      IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  ShopItemInputWidget(
                    nameCtrl: _shopNameCtrl,
                    amountCtrl: _shopAmountCtrl,
                    vehCtrl: _vehCtrl,
                    items: _data.items,
                    onAddShop: () async {
                      final amt = double.tryParse(_shopAmountCtrl.text.trim()) ?? 0.0;
                      if (amt > 0) {
                        _data.items.insert(
                          0,
                          ShopDebtItem(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            shopName: _shopNameCtrl.text.trim().isNotEmpty ? _shopNameCtrl.text.trim() : 'Shop',
                            amount: amt,
                            date: DateFormat('dd-MM-yyyy').format(DateTime.now()),
                          ),
                        );
                        _shopNameCtrl.clear();
                        _shopAmountCtrl.clear();
                        await _save();
                        setState(() {});
                      }
                    },
                    onDeleteShop: (idx) async {
                      _data.items.removeAt(idx);
                      await _save();
                      setState(() {});
                    },
                    onChangedVehicle: (_) {
                      _save();
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 8),
                  ShopPaymentInputWidget(
                    amtCtrl: _payAmtCtrl,
                    dateCtrl: _payDateCtrl,
                    payments: _data.payments,
                    onAddPayment: () async {
                      final amt = double.tryParse(_payAmtCtrl.text.trim()) ?? 0.0;
                      if (amt > 0) {
                        _data.payments.insert(
                          0,
                          ShopPaymentItem(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            amount: amt,
                            date: _payDateCtrl.text.trim().isNotEmpty ? _payDateCtrl.text.trim() : DateFormat('dd-MM-yyyy').format(DateTime.now()),
                          ),
                        );
                        _payAmtCtrl.clear();
                        await _save();
                        setState(() {});
                      }
                    },
                    onDeletePayment: (idx) async {
                      _data.payments.removeAt(idx);
                      await _save();
                      setState(() {});
                    },
                  ),
                  const SizedBox(height: 8),
                  ShopDebtSummaryWidget(
                    totalShops: _data.totalShopDebts,
                    vehicleCharge: double.tryParse(_vehCtrl.text.trim()) ?? _data.vehicleCharge,
                    paid: _data.totalPaid > 0 ? _data.totalPaid : widget.client.advanceReceived,
                    clientBalance: widget.client.balanceDue,
                  ),
                ],
              ),
            ),
    );
  }
}
