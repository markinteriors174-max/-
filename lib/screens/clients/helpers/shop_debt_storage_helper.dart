import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../services/customer_sync_service.dart';
import 'shop_debt_item.dart';

class ShopDebtStorageHelper {
  static String _getKey(String unit) => 'pcm_shop_debts_${_clean(unit)}';
  static String _getPayKey(String unit) => 'pcm_shop_pays_${_clean(unit)}';
  static String _getVehicleKey(String unit) => 'pcm_vehicle_charge_${_clean(unit)}';
  static String _getBillKey(String unit) => 'pcm_total_bill_${_clean(unit)}';

  static String _clean(String unit) => unit.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '').toUpperCase();

  static Future<ShopDebtSummaryData> loadData(String unitNumber) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getString(_getKey(unitNumber));
      final rawPays = prefs.getString(_getPayKey(unitNumber));
      final vehicle = prefs.getDouble(_getVehicleKey(unitNumber));
      final bill = prefs.getDouble(_getBillKey(unitNumber));

      if (rawList == null && rawPays == null && vehicle == null && bill == null) {
        final cloud = await CustomerSyncService.instance.getCustomFieldFromCloud(unitNumber, 'shopDebts');
        if (cloud is Map) {
          List<ShopDebtItem> cItems = [];
          if (cloud['items'] is List) {
            cItems = (cloud['items'] as List).map((e) => ShopDebtItem.fromMap(Map<String, dynamic>.from(e))).toList();
          }
          List<ShopPaymentItem> cPays = [];
          if (cloud['payments'] is List) {
            cPays = (cloud['payments'] as List).map((e) => ShopPaymentItem.fromMap(Map<String, dynamic>.from(e))).toList();
          }
          final cVeh = (cloud['vehicle_charge'] as num?)?.toDouble() ?? 0.0;
          final cBill = (cloud['total_bill'] as num?)?.toDouble() ?? 0.0;
          final res = ShopDebtSummaryData(items: cItems, payments: cPays, vehicleCharge: cVeh, totalBillAmount: cBill);
          await saveData(unitNumber, res);
          return res;
        }
      }

      List<ShopDebtItem> items = [];
      if (rawList != null && rawList.isNotEmpty) {
        final List<dynamic> list = jsonDecode(rawList);
        items = list.map((e) => ShopDebtItem.fromMap(Map<String, dynamic>.from(e))).toList();
      }

      List<ShopPaymentItem> payments = [];
      if (rawPays != null && rawPays.isNotEmpty) {
        final List<dynamic> list = jsonDecode(rawPays);
        payments = list.map((e) => ShopPaymentItem.fromMap(Map<String, dynamic>.from(e))).toList();
      }

      return ShopDebtSummaryData(
        items: items,
        payments: payments,
        vehicleCharge: vehicle ?? 0.0,
        totalBillAmount: bill ?? 0.0,
      );
    } catch (_) {
      return ShopDebtSummaryData(items: [], payments: [], vehicleCharge: 0.0);
    }
  }

  static Future<void> saveData(String unitNumber, ShopDebtSummaryData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = jsonEncode(data.items.map((i) => i.toMap()).toList());
      final rawPays = jsonEncode(data.payments.map((p) => p.toMap()).toList());
      await prefs.setString(_getKey(unitNumber), rawList);
      await prefs.setString(_getPayKey(unitNumber), rawPays);
      await prefs.setDouble(_getVehicleKey(unitNumber), data.vehicleCharge);
      await prefs.setDouble(_getBillKey(unitNumber), data.totalBillAmount);

      CustomerSyncService.instance.syncCustomFieldToCloud(
        unitNumber,
        'shopDebts',
        {
          'items': data.items.map((i) => i.toMap()).toList(),
          'payments': data.payments.map((p) => p.toMap()).toList(),
          'vehicle_charge': data.vehicleCharge,
          'total_bill': data.totalBillAmount,
        },
      ).catchError((_) {});
    } catch (_) {}
  }
}
