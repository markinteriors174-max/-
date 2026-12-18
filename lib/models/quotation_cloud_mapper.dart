import 'quotation.dart';
import '../models/rental_model.dart';

class QuotationCloudMapper {
  static int? _toInt(dynamic v) => v is int ? v : int.tryParse('${v ?? ''}');

  static bool _toBool(dynamic v, {bool fallback = false}) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) return v.toLowerCase() == 'true' || v == '1';
    return fallback;
  }

  static Map<String, dynamic> _normalizeItemMap(Map raw) {
    final m = Map<String, dynamic>.from(raw);
    m['id'] = _toInt(m['id']);
    m['quotationId'] = _toInt(m['quotationId']);
    m['roomName'] ??= m['room_name'] ?? m['room'] ?? m['name'] ?? '';
    m['ceilingType'] ??= m['ceiling_type'] ?? m['type'] ?? '';
    m['unit'] ??= m['unitLabel'] ?? m['unit_label'] ?? 'Meter';
    m['amount'] ??= m['totalAmount'] ?? m['total_amount'] ?? 0.0;
    return m;
  }

  static Map<String, dynamic> toCloudMap(Quotation q) {
    final normUnit = Quotation.sanitizeUnitNumber(q.unitNumber);
    final siteId = normUnit.replaceAll('#', '').trim();
    final encodedItems = q.items.map((e) => e.toMap(q.id ?? 0)).toList();
    return {
      ...q.toMap(),
      'siteId': siteId,
      'quoteId': normUnit,
      'totalContract': q.totalAmount,
      'totalReceived': q.paidAmount,
      'balanceDue': q.balanceAmount,
      'includeWastage': q.includeWastage,
      'includeDigitalSignature': q.includeDigitalSignature,
      'includeBankDetails': q.includeBankDetails,
      'isManualOverride': q.isManualOverride,
      'showAdvanceStage': q.showAdvanceStage,
      'showInstallStage': q.showInstallStage,
      'showFinalStage': q.showFinalStage,
      'discount': q.discount,
      'rateTiers': q.rateTiers,
      'partnerInfo': {
        'name': q.partnerName ?? '',
        'phone': q.partnerPhone ?? '',
        'location': q.partnerLocation ?? '',
      },
      'partnerName': q.partnerName ?? '',
      'partnerPhone': q.partnerPhone ?? '',
      'partnerLocation': q.partnerLocation ?? '',
      'items': encodedItems,
      'rooms': encodedItems,
      'materials': q.materials.map((e) => e.toMap(q.id ?? 0)).toList(),
      'rentals': q.rentals
          .map((e) => {
                'itemName': e.itemName,
                'siteName': e.siteName,
                'startDate': e.startDate.toIso8601String(),
                'dailyRate': e.dailyRate,
                'quantity': e.quantity,
                'status': e.status,
              })
          .toList(),
      'payments': q.payments.map((e) => e.toMap(q.id ?? 0)).toList(),
      'isFinished': q.isFinished,
      'finishedAt': q.finishedAt?.toIso8601String(),
      'isDeleted': q.isDeleted,
    };
  }

  static Quotation fromCloudMap(Map<String, dynamic> rawMap) {
    final map = Map<String, dynamic>.from(rawMap);
    map['id'] = _toInt(map['id']);
    map['totalAmount'] ??= map['totalContract'] ?? map['total_contract_amount'] ?? 0.0;
    map['paidAmount'] ??= map['totalReceived'] ?? map['advance_received'] ?? map['paid_amount'] ?? 0.0;
    map['balanceAmount'] ??= map['balanceDue'] ?? map['balance_due'] ?? 0.0;
    map['discount'] ??= map['discount_amount'] ?? 0.0;
    map['includeWastage'] = _toBool(map['includeWastage']) ? 1 : 0;
    map['includeDigitalSignature'] = _toBool(map['includeDigitalSignature']) ? 1 : 0;
    map['includeBankDetails'] = _toBool(map['includeBankDetails'], fallback: true) ? 1 : 0;
    map['isManualOverride'] = _toBool(map['isManualOverride'] ?? map['is_manual_override']) ? 1 : 0;
    map['showAdvanceStage'] = _toBool(map['showAdvanceStage'] ?? map['show_advance_stage'], fallback: true) ? 1 : 0;
    map['showInstallStage'] = _toBool(map['showInstallStage'] ?? map['show_install_stage'], fallback: true) ? 1 : 0;
    map['showFinalStage'] = _toBool(map['showFinalStage'] ?? map['show_final_stage'], fallback: true) ? 1 : 0;
    map['isFinished'] = _toBool(map['isFinished'] ?? map['is_finished']) ? 1 : 0;
    map['finishedAt'] = map['finishedAt'] ?? map['finished_at'];
    map['isDeleted'] = _toBool(map['isDeleted'] ?? map['is_deleted']) ? 1 : 0;

    final rawList = (map['items'] is List && (map['items'] as List).isNotEmpty)
        ? map['items'] as List
        : ((map['rooms'] is List && (map['rooms'] as List).isNotEmpty)
            ? map['rooms'] as List
            : (map['rooms_data'] is List ? map['rooms_data'] as List : const []));

    final items = rawList.whereType<Map>().map((e) => QuotationItem.fromMap(_normalizeItemMap(e))).toList();
    final materials = (map['materials'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => MaterialAssignment.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    final rentals = (map['rentals'] as List? ?? const []).whereType<Map>().map((e) {
      final m = Map<String, dynamic>.from(e);
      return RentalRecord(
        id: m['id']?.toString() ?? '',
        itemName: m['itemName']?.toString() ?? '',
        siteName: m['siteName']?.toString() ?? '',
        siteId: m['quotationId']?.toString() ?? '',
        startDate: DateTime.tryParse(m['startDate']?.toString() ?? '') ?? DateTime.now(),
        dailyRate: (m['dailyRate'] as num?)?.toDouble() ?? 0.0,
        quantity: (m['quantity'] as num?)?.toDouble() ?? 0.0,
        status: m['status']?.toString() ?? '',
      );
    }).toList();
    final payments = (map['payments'] as List? ?? const [])
        .whereType<Map>()
        .map((e) => PaymentRecord.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    return Quotation.fromMap(map, items, materials: materials, rentals: rentals, payments: payments);
  }
}
