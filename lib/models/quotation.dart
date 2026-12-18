import 'dart:convert';
import 'quotation_cloud_mapper.dart';
import 'rental_model.dart';

class Quotation {
  final int? id;
  final String unitNumber;
  final String clientName;
  final String clientPhone;
  final String clientLocation;
  final String date;
  final double totalAmount;
  final double paidAmount;
  final double balanceAmount;
  final List<QuotationItem> items;
  final List<MaterialAssignment> materials;
  final List<RentalRecord> rentals;
  final List<PaymentRecord> payments;
  
  // Geolocation & Billing
  final double? latitude;
  final double? longitude;
  final double surcharge;

  // Manual Adjustments
  final double manualAmount;
  final bool isManualOverride;
  final double manualWeight;
  final double advancePayment;
  final String? locationFolder;
  final bool includeWastage;
  final bool includeDigitalSignature;
  final bool includeBankDetails;
  final double? originalAmount;
  final String? revisionNote;
  
  // Global pricing settings
  final double globalMaterialCost;
  final double globalMargin;
  final double discount;

  // Project Progress & Approval status
  final String projectStatus;
  final String? approvalSignature;
  final List<Map<String, dynamic>> rateTiers;

  // Quotation Authority / Partner Details
  final String? partnerName;
  final String? partnerPhone;
  final String? partnerLocation;

  // Sheet Quality Specifications
  final String? sheetName;
  final String? companyBrand;
  final String? sheetWidth;
  final String? sheetLength;
  final String? sheetThickness;
  final String? fireResistance;
  final String? moistureResistance;
  final String? qualitySummary;
  final String? companyWarranty;
  final bool isWaterproof;
  final bool isFireResistant;

  // Channel Quality Specifications
  final String? channelBrand;
  final String? channelWidth;
  final String? channelLength;
  final String? channelThickness;
  final bool isChannelRustProof;
  final String? channelAntiRustStatus;
  final String? channelBrandQuality;
  final bool includeQualityInPdf;

  // Custom Payment Stage Toggles
  final bool showAdvanceStage;
  final bool showInstallStage;
  final bool showFinalStage;

  // Finished & Deleted Sites Status
  final bool isFinished;
  final DateTime? finishedAt;
  final bool isDeleted;

  Quotation({
    this.id,
    required this.unitNumber,
    required this.clientName,
    required this.clientPhone,
    required this.clientLocation,
    required this.date,
    required this.totalAmount,
    required this.paidAmount,
    required this.balanceAmount,
    required this.items,
    this.materials = const [],
    this.rentals = const [],
    this.payments = const [],
    this.latitude,
    this.longitude,
    this.surcharge = 0,
    this.manualAmount = 0,
    this.isManualOverride = false,
    this.manualWeight = 0,
    this.advancePayment = 0,
    this.locationFolder,
    this.includeWastage = false,
    this.includeDigitalSignature = false,
    this.includeBankDetails = true,
    this.includeQualityInPdf = true,
    this.showAdvanceStage = true,
    this.showInstallStage = true,
    this.showFinalStage = true,
    this.originalAmount,
    this.revisionNote,
    this.globalMaterialCost = 0.0,
    this.globalMargin = 0.0,
    this.discount = 0.0,
    this.projectStatus = 'Planning',
    this.approvalSignature,
    this.rateTiers = const [],
    this.partnerName,
    this.partnerPhone,
    this.partnerLocation,
    this.sheetName = 'Gypsum Board',
    this.companyBrand = 'PCM WAYANAD',
    this.sheetWidth = '4 Ft',
    this.sheetLength = '6 Ft',
    this.sheetThickness = '12 mm',
    this.fireResistance = 'Class A / Non-combustible core (30–60 min fire rating)',
    this.moistureResistance = '15–20% Standard (MR Green Board variant up to 85%)',
    this.qualitySummary = 'Smooth seamless joint finish, thermal & acoustic insulation, crack-free ceiling finish.',
    this.companyWarranty = '10 Years Manufacturer Warranty (Indoor Conditions)',
    this.isWaterproof = false,
    this.isFireResistant = true,
    this.channelBrand = 'Gyproc Ultra',
    this.channelWidth = '80 mm',
    this.channelLength = '12 Ft (3600 mm)',
    this.channelThickness = '0.50 mm (26 Gauge)',
    this.isChannelRustProof = true,
    this.channelAntiRustStatus = 'Rust-Proof — Heavy Galvanized Zinc Coating',
    this.channelBrandQuality = 'Saint-Gobain Gyproc Ultra high-tensile galvanized steel framing, zero bending/sagging, 100% anti-rust zinc coating.',
    this.isFinished = false,
    this.finishedAt,
    this.isDeleted = false,
  });

  static String sanitizeUnitNumber(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    var clean = raw.trim();
    while (clean.startsWith('#')) {
      clean = clean.substring(1).trim();
    }
    clean = clean.replaceAll(RegExp(r'^(pcm-ms-|pcm-|unit-|unit)\s*', caseSensitive: false), '').trim();
    clean = clean.replaceAll(RegExp(r'^(pcm-ms-|pcm-|unit-|unit)\s*', caseSensitive: false), '').trim();
    clean = clean.replaceAll(RegExp(r'UNIT-?', caseSensitive: false), '').trim();
    if (clean.isEmpty) return '';
    return '# PCM-$clean';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'unitNumber': sanitizeUnitNumber(unitNumber),
      'clientName': clientName,
      'clientPhone': clientPhone,
      'clientLocation': clientLocation,
      'date': date,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'balanceAmount': balanceAmount,
      'latitude': latitude,
      'longitude': longitude,
      'locationFolder': locationFolder,
      'manualAmount': manualAmount,
      'isManualOverride': isManualOverride ? 1 : 0,
      'manualWeight': manualWeight,
      'advancePayment': advancePayment,
      'includeWastage': includeWastage ? 1 : 0,
      'includeDigitalSignature': includeDigitalSignature ? 1 : 0,
      'includeBankDetails': includeBankDetails ? 1 : 0,
      'originalAmount': originalAmount,
      'revisionNote': revisionNote,
      'globalMaterialCost': globalMaterialCost,
      'globalMargin': globalMargin,
      'discount': discount,
      'projectStatus': projectStatus,
      'approvalSignature': approvalSignature,
      'rateTiers': jsonEncode(rateTiers),
      'partnerName': partnerName,
      'partnerPhone': partnerPhone,
      'partnerLocation': partnerLocation,
      'sheetName': sheetName,
      'companyBrand': companyBrand,
      'sheetWidth': sheetWidth,
      'sheetLength': sheetLength,
      'sheetThickness': sheetThickness,
      'fireResistance': fireResistance,
      'moistureResistance': moistureResistance,
      'qualitySummary': qualitySummary,
      'companyWarranty': companyWarranty,
      'isWaterproof': isWaterproof ? 1 : 0,
      'isFireResistant': isFireResistant ? 1 : 0,
      'channelBrand': channelBrand,
      'channelWidth': channelWidth,
      'channelLength': channelLength,
      'channelThickness': channelThickness,
      'isChannelRustProof': isChannelRustProof ? 1 : 0,
      'channelAntiRustStatus': channelAntiRustStatus,
      'channelBrandQuality': channelBrandQuality,
      'includeQualityInPdf': includeQualityInPdf ? 1 : 0,
      'showAdvanceStage': showAdvanceStage ? 1 : 0,
      'showInstallStage': showInstallStage ? 1 : 0,
      'showFinalStage': showFinalStage ? 1 : 0,
      'isFinished': isFinished ? 1 : 0,
      'finishedAt': finishedAt?.toIso8601String(),
      'isDeleted': isDeleted ? 1 : 0,
    };
  }

  static List<Map<String, dynamic>> _decodeRateTiers(dynamic raw) {
    if (raw is List) return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      } catch (_) {}
    }
    return const [];
  }

  Map<String, dynamic> toCloudMap() => QuotationCloudMapper.toCloudMap(this);

  Quotation copyWith({
    int? id,
    String? unitNumber,
    String? clientName,
    String? clientPhone,
    String? clientLocation,
    String? date,
    double? totalAmount,
    double? paidAmount,
    double? balanceAmount,
    List<QuotationItem>? items,
    List<MaterialAssignment>? materials,
    List<RentalRecord>? rentals,
    List<PaymentRecord>? payments,
    double? latitude,
    double? longitude,
    double? surcharge,
    double? manualAmount,
    bool? isManualOverride,
    double? manualWeight,
    double? advancePayment,
    String? locationFolder,
    bool? includeWastage,
    bool? includeDigitalSignature,
    bool? includeBankDetails,
    double? originalAmount,
    String? revisionNote,
    double? globalMaterialCost,
    double? globalMargin,
    double? discount,
    String? projectStatus,
    String? approvalSignature,
    List<Map<String, dynamic>>? rateTiers,
    String? partnerName,
    String? partnerPhone,
    String? partnerLocation,
    String? sheetName,
    String? companyBrand,
    String? sheetWidth,
    String? sheetLength,
    String? sheetThickness,
    String? fireResistance,
    String? moistureResistance,
    String? qualitySummary,
    String? companyWarranty,
    bool? isWaterproof,
    bool? isFireResistant,
    String? channelBrand,
    String? channelWidth,
    String? channelLength,
    String? channelThickness,
    bool? isChannelRustProof,
    String? channelAntiRustStatus,
    String? channelBrandQuality,
    bool? includeQualityInPdf,
    bool? showAdvanceStage,
    bool? showInstallStage,
    bool? showFinalStage,
    bool? isFinished,
    DateTime? finishedAt,
    bool? isDeleted,
  }) {
    return Quotation(
      id: id ?? this.id,
      unitNumber: unitNumber ?? this.unitNumber,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      clientLocation: clientLocation ?? this.clientLocation,
      date: date ?? this.date,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      balanceAmount: balanceAmount ?? this.balanceAmount,
      items: items ?? this.items,
      materials: materials ?? this.materials,
      rentals: rentals ?? this.rentals,
      payments: payments ?? this.payments,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      surcharge: surcharge ?? this.surcharge,
      manualAmount: manualAmount ?? this.manualAmount,
      isManualOverride: isManualOverride ?? this.isManualOverride,
      manualWeight: manualWeight ?? this.manualWeight,
      advancePayment: advancePayment ?? this.advancePayment,
      locationFolder: locationFolder ?? this.locationFolder,
      includeWastage: includeWastage ?? this.includeWastage,
      includeDigitalSignature: includeDigitalSignature ?? this.includeDigitalSignature,
      includeBankDetails: includeBankDetails ?? this.includeBankDetails,
      originalAmount: originalAmount ?? this.originalAmount,
      revisionNote: revisionNote ?? this.revisionNote,
      globalMaterialCost: globalMaterialCost ?? this.globalMaterialCost,
      globalMargin: globalMargin ?? this.globalMargin,
      discount: discount ?? this.discount,
      projectStatus: projectStatus ?? this.projectStatus,
      approvalSignature: approvalSignature ?? this.approvalSignature,
      rateTiers: rateTiers ?? this.rateTiers,
      partnerName: partnerName ?? this.partnerName,
      partnerPhone: partnerPhone ?? this.partnerPhone,
      partnerLocation: partnerLocation ?? this.partnerLocation,
      sheetName: sheetName ?? this.sheetName,
      companyBrand: companyBrand ?? this.companyBrand,
      sheetWidth: sheetWidth ?? this.sheetWidth,
      sheetLength: sheetLength ?? this.sheetLength,
      sheetThickness: sheetThickness ?? this.sheetThickness,
      fireResistance: fireResistance ?? this.fireResistance,
      moistureResistance: moistureResistance ?? this.moistureResistance,
      qualitySummary: qualitySummary ?? this.qualitySummary,
      companyWarranty: companyWarranty ?? this.companyWarranty,
      isWaterproof: isWaterproof ?? this.isWaterproof,
      isFireResistant: isFireResistant ?? this.isFireResistant,
      channelBrand: channelBrand ?? this.channelBrand,
      channelWidth: channelWidth ?? this.channelWidth,
      channelLength: channelLength ?? this.channelLength,
      channelThickness: channelThickness ?? this.channelThickness,
      isChannelRustProof: isChannelRustProof ?? this.isChannelRustProof,
      channelAntiRustStatus: channelAntiRustStatus ?? this.channelAntiRustStatus,
      channelBrandQuality: channelBrandQuality ?? this.channelBrandQuality,
      includeQualityInPdf: includeQualityInPdf ?? this.includeQualityInPdf,
      showAdvanceStage: showAdvanceStage ?? this.showAdvanceStage,
      showInstallStage: showInstallStage ?? this.showInstallStage,
      showFinalStage: showFinalStage ?? this.showFinalStage,
      isFinished: isFinished ?? this.isFinished,
      finishedAt: finishedAt ?? this.finishedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  factory Quotation.fromMap(Map<String, dynamic> map, List<QuotationItem> items, {List<MaterialAssignment> materials = const [], List<RentalRecord> rentals = const [], List<PaymentRecord> payments = const []}) {
    var rawName = (map['clientName'] ?? map['client_name'] ?? map['name'])?.toString().trim() ?? '';
    var rawPhone = (map['clientPhone'] ?? map['phone_number'] ?? map['phoneNumber'] ?? map['phone'])?.toString().trim() ?? '';

    String cleanPhone = rawPhone.replaceAll(RegExp(r'[^\d+]'), '').trim();
    String extraNameFromPhone = rawPhone.replaceAll(RegExp(r'[\d+\s\-]'), '').trim();

    if (rawName.isEmpty || rawName.toUpperCase() == 'SITE DRAFT') {
      if (extraNameFromPhone.isNotEmpty) {
        rawName = extraNameFromPhone;
      }
    }

    return Quotation(
      id: map['id'],
      unitNumber: sanitizeUnitNumber(map['unitNumber']?.toString() ?? map['unit_number']?.toString()),
      clientName: rawName.isNotEmpty ? rawName : 'SITE DRAFT',
      clientPhone: cleanPhone,
      clientLocation: map['clientLocation'] ?? map['site_location'] ?? map['location'] ?? '',
      date: map['date'] ?? '',
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (map['paidAmount'] as num?)?.toDouble() ?? 0.0,
      balanceAmount: (map['balanceAmount'] as num?)?.toDouble() ?? 0.0,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      surcharge: (map['surcharge'] as num?)?.toDouble() ?? 0.0,
      manualAmount: (map['manualAmount'] as num?)?.toDouble() ?? 0.0,
      isManualOverride: map['isManualOverride'] == 1 || map['isManualOverride'] == true || map['is_manual_override'] == 1 || map['is_manual_override'] == true,
      manualWeight: (map['manualWeight'] as num?)?.toDouble() ?? 0.0,
      advancePayment: (map['advancePayment'] as num?)?.toDouble() ?? 0.0,
      locationFolder: map['locationFolder'],
      includeWastage: map['includeWastage'] == 1 || map['includeWastage'] == true,
      includeDigitalSignature: map['includeDigitalSignature'] == 1 || map['includeDigitalSignature'] == true,
      includeBankDetails: map['includeBankDetails'] != 0 && map['includeBankDetails'] != false,
      originalAmount: (map['originalAmount'] as num?)?.toDouble(),
      revisionNote: map['revisionNote'],
      globalMaterialCost: (map['globalMaterialCost'] as num?)?.toDouble() ?? 0.0,
      globalMargin: (map['globalMargin'] as num?)?.toDouble() ?? 0.0,
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      projectStatus: map['projectStatus'] ?? 'Planning',
      approvalSignature: map['approvalSignature'],
      rateTiers: _decodeRateTiers(map['rateTiers']),
      partnerName: (map['partnerInfo'] is Map ? map['partnerInfo']['name'] : null) ?? map['partnerName'] ?? map['partner_name'],
      partnerPhone: (map['partnerInfo'] is Map ? map['partnerInfo']['phone'] : null) ?? map['partnerPhone'] ?? map['partner_phone'],
      partnerLocation: (map['partnerInfo'] is Map ? map['partnerInfo']['location'] : null) ?? map['partnerLocation'] ?? map['partner_location'],
      sheetName: map['sheetName'] ?? map['sheet_name'] ?? 'Gypsum Board',
      companyBrand: map['companyBrand'] ?? map['company_brand'] ?? 'PCM WAYANAD',
      sheetWidth: map['sheetWidth'] ?? map['sheet_width'] ?? '4 Ft',
      sheetLength: map['sheetLength'] ?? map['sheet_length'] ?? '6 Ft',
      sheetThickness: map['sheetThickness'] ?? map['sheet_thickness'] ?? '12 mm',
      fireResistance: map['fireResistance'] ?? map['fire_resistance'],
      moistureResistance: map['moistureResistance'] ?? map['moisture_resistance'],
      qualitySummary: map['qualitySummary'] ?? map['quality_summary'],
      companyWarranty: map['companyWarranty'] ?? map['company_warranty'] ?? '10 Years Manufacturer Warranty (Indoor Conditions)',
      isWaterproof: map['isWaterproof'] == 1 || map['isWaterproof'] == true,
      isFireResistant: map['isFireResistant'] != 0 && map['isFireResistant'] != false,
      channelBrand: map['channelBrand'] ?? map['channel_brand'] ?? 'Gyproc Ultra',
      channelWidth: map['channelWidth'] ?? map['channel_width'] ?? '80 mm',
      channelLength: map['channelLength'] ?? map['channel_length'] ?? '12 Ft (3600 mm)',
      channelThickness: map['channelThickness'] ?? map['channel_thickness'] ?? '0.50 mm (26 Gauge)',
      isChannelRustProof: map['isChannelRustProof'] != 0 && map['isChannelRustProof'] != false,
      channelAntiRustStatus: map['channelAntiRustStatus'] ?? map['channel_anti_rust_status'] ?? 'Rust-Proof — Heavy Galvanized Zinc Coating',
      channelBrandQuality: map['channelBrandQuality'] ?? map['channel_brand_quality'] ?? 'Saint-Gobain Gyproc Ultra high-tensile galvanized steel framing, zero bending/sagging, 100% anti-rust zinc coating.',
      includeQualityInPdf: map['includeQualityInPdf'] != 0 && map['includeQualityInPdf'] != false,
      showAdvanceStage: map['showAdvanceStage'] != 0 && map['showAdvanceStage'] != false && map['show_advance_stage'] != 0 && map['show_advance_stage'] != false,
      showInstallStage: map['showInstallStage'] != 0 && map['showInstallStage'] != false && map['show_install_stage'] != 0 && map['show_install_stage'] != false,
      showFinalStage: map['showFinalStage'] != 0 && map['showFinalStage'] != false && map['show_final_stage'] != 0 && map['show_final_stage'] != false,
      isFinished: map['isFinished'] == 1 || map['isFinished'] == true || map['is_finished'] == 1 || map['is_finished'] == true,
      finishedAt: map['finishedAt'] != null ? DateTime.tryParse(map['finishedAt'].toString()) : (map['finished_at'] != null ? DateTime.tryParse(map['finished_at'].toString()) : null),
      isDeleted: map['isDeleted'] == 1 || map['isDeleted'] == true || map['is_deleted'] == 1 || map['is_deleted'] == true,
      items: items,
      materials: materials,
      rentals: rentals,
      payments: payments,
    );
  }

  factory Quotation.fromCloudMap(Map<String, dynamic> map) =>
      QuotationCloudMapper.fromCloudMap(map);
}

class MaterialAssignment {
  final int? id;
  final int? quotationId;
  final String materialName;
  final String unit;
  final double rate;
  final double quantity;
  final double amount;

  MaterialAssignment({
    this.id,
    this.quotationId,
    required this.materialName,
    required this.unit,
    required this.rate,
    required this.quantity,
    required this.amount,
  });

  Map<String, dynamic> toMap(int quotationId) {
    return {
      'id': id,
      'quotationId': quotationId,
      'materialName': materialName,
      'unit': unit,
      'rate': rate,
      'quantity': quantity,
      'amount': amount,
    };
  }

  factory MaterialAssignment.fromMap(Map<String, dynamic> map) {
    return MaterialAssignment(
      id: map['id'],
      quotationId: map['quotationId'],
      materialName: map['materialName'] ?? '',
      unit: map['unit'] ?? '',
      rate: (map['rate'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0.0,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// RentalAssignment is deprecated in favor of RentalRecord in rental_model.dart

class QuotationItem {
  final int? id;
  final int? quotationId;
  final String roomName;
  final String ceilingType;
  final String unit;
  final double length;
  final double width;
  final double height;
  final double quantity;
  final double area;
  final double rate;
  final double amount;
  final double heightExtra;
  final double thickness;
  final String? brandName;
  final String designName;
  
  // Advanced Room Management fields
  final String floor;
  final String roomNumber;
  final String colorPattern;
  
  // Ceiling design fields
  final bool isCeilingDesign;
  final bool hasCentralDesign;
  final double centralArea;
  final double centralRate;
  final double centralLength;
  final double centralWidth;
  final double centralQuantity;
  final String centralUnit;
  final bool hasCove;
  final double coveRft;
  final double coveRate;
  final double coveLength;
  final double coveWidth;
  final double coveQuantity;
  final double coveLength2;
  final double coveWidth2;
  final double coveQuantity2;
  final String coveUnit;
  final bool isHidden;
  final bool isSelected;
  final String? sheetName;
  final String? companyBrand;
  final String? sheetWidth;
  final String? sheetLength;
  final String? sheetThickness;
  final String? companyWarranty;
  final String? channelBrand;
  final String? channelThickness;

  QuotationItem({
    this.id,
    this.quotationId,
    required this.roomName,
    required this.ceilingType,
    required this.unit,
    required this.length,
    required this.width,
    required this.height,
    required this.quantity,
    required this.area,
    required this.rate,
    required this.amount,
    this.heightExtra = 0,
    this.thickness = 0,
    this.brandName,
    this.designName = 'Standard Design',
    this.floor = 'Ground Floor',
    this.roomNumber = '',
    this.colorPattern = 'Warm White (3000K)',
    this.isCeilingDesign = false,
    this.hasCentralDesign = false,
    this.centralArea = 0.0,
    this.centralRate = 0.0,
    this.centralLength = 0.0,
    this.centralWidth = 0.0,
    this.centralQuantity = 1.0,
    this.centralUnit = 'Meter',
    this.hasCove = false,
    this.coveRft = 0.0,
    this.coveRate = 0.0,
    this.coveLength = 0.0,
    this.coveWidth = 0.0,
    this.coveQuantity = 1.0,
    this.coveLength2 = 0.0,
    this.coveWidth2 = 0.0,
    this.coveQuantity2 = 1.0,
    this.coveUnit = 'Meter',
    this.isHidden = false,
    this.isSelected = true,
    this.sheetName,
    this.companyBrand,
    this.sheetWidth,
    this.sheetLength,
    this.sheetThickness,
    this.companyWarranty,
    this.channelBrand,
    this.channelThickness,
  });

  QuotationItem copyWith({
    int? id,
    int? quotationId,
    String? roomName,
    String? ceilingType,
    String? unit,
    double? length,
    double? width,
    double? height,
    double? quantity,
    double? area,
    double? rate,
    double? amount,
    double? heightExtra,
    double? thickness,
    String? brandName,
    String? designName,
    String? floor,
    String? roomNumber,
    String? colorPattern,
    bool? isCeilingDesign,
    bool? hasCentralDesign,
    double? centralArea,
    double? centralRate,
    double? centralLength,
    double? centralWidth,
    double? centralQuantity,
    String? centralUnit,
    bool? hasCove,
    double? coveRft,
    double? coveRate,
    double? coveLength,
    double? coveWidth,
    double? coveQuantity,
    double? coveLength2,
    double? coveWidth2,
    double? coveQuantity2,
    String? coveUnit,
    bool? isHidden,
    bool? isSelected,
    String? sheetName,
    String? companyBrand,
    String? sheetWidth,
    String? sheetLength,
    String? sheetThickness,
    String? companyWarranty,
    String? channelBrand,
    String? channelThickness,
  }) {
    return QuotationItem(
      id: id ?? this.id,
      quotationId: quotationId ?? this.quotationId,
      roomName: roomName ?? this.roomName,
      ceilingType: ceilingType ?? this.ceilingType,
      unit: unit ?? this.unit,
      length: length ?? this.length,
      width: width ?? this.width,
      height: height ?? this.height,
      quantity: quantity ?? this.quantity,
      area: area ?? this.area,
      rate: rate ?? this.rate,
      amount: amount ?? this.amount,
      heightExtra: heightExtra ?? this.heightExtra,
      thickness: thickness ?? this.thickness,
      brandName: brandName ?? this.brandName,
      designName: designName ?? this.designName,
      floor: floor ?? this.floor,
      roomNumber: roomNumber ?? this.roomNumber,
      colorPattern: colorPattern ?? this.colorPattern,
      isCeilingDesign: isCeilingDesign ?? this.isCeilingDesign,
      hasCentralDesign: hasCentralDesign ?? this.hasCentralDesign,
      centralArea: centralArea ?? this.centralArea,
      centralRate: centralRate ?? this.centralRate,
      centralLength: centralLength ?? this.centralLength,
      centralWidth: centralWidth ?? this.centralWidth,
      centralQuantity: centralQuantity ?? this.centralQuantity,
      centralUnit: centralUnit ?? this.centralUnit,
      hasCove: hasCove ?? this.hasCove,
      coveRft: coveRft ?? this.coveRft,
      coveRate: coveRate ?? this.coveRate,
      coveLength: coveLength ?? this.coveLength,
      coveWidth: coveWidth ?? this.coveWidth,
      coveQuantity: coveQuantity ?? this.coveQuantity,
      coveLength2: coveLength2 ?? this.coveLength2,
      coveWidth2: coveWidth2 ?? this.coveWidth2,
      coveQuantity2: coveQuantity2 ?? this.coveQuantity2,
      coveUnit: coveUnit ?? this.coveUnit,
      isHidden: isHidden ?? this.isHidden,
      isSelected: isSelected ?? this.isSelected,
      sheetName: sheetName ?? this.sheetName,
      companyBrand: companyBrand ?? this.companyBrand,
      sheetWidth: sheetWidth ?? this.sheetWidth,
      sheetLength: sheetLength ?? this.sheetLength,
      sheetThickness: sheetThickness ?? this.sheetThickness,
      companyWarranty: companyWarranty ?? this.companyWarranty,
      channelBrand: channelBrand ?? this.channelBrand,
      channelThickness: channelThickness ?? this.channelThickness,
    );
  }

  Map<String, dynamic> toMap(int quotationId) {
    return {
      'id': id,
      'quotationId': quotationId,
      'roomName': roomName,
      'ceilingType': ceilingType,
      'unit': unit,
      'length': length,
      'width': width,
      'height': height,
      'quantity': quantity,
      'area': area,
      'rate': rate,
      'amount': amount,
      'heightExtra': heightExtra,
      'thickness': thickness,
      'brandName': brandName,
      'designName': designName,
      'floor': floor,
      'roomNumber': roomNumber,
      'colorPattern': colorPattern,
      'isCeilingDesign': isCeilingDesign ? 1 : 0,
      'hasCentralDesign': hasCentralDesign ? 1 : 0,
      'centralArea': centralArea,
      'centralRate': centralRate,
      'centralLength': centralLength,
      'centralWidth': centralWidth,
      'centralQuantity': centralQuantity,
      'centralUnit': centralUnit,
      'hasCove': hasCove ? 1 : 0,
      'coveRft': coveRft,
      'coveRate': coveRate,
      'coveLength': coveLength,
      'coveWidth': coveWidth,
      'coveQuantity': coveQuantity,
      'coveLength2': coveLength2,
      'coveWidth2': coveWidth2,
      'coveQuantity2': coveQuantity2,
      'coveUnit': coveUnit,
      'isHidden': isHidden ? 1 : 0,
      'isSelected': isSelected ? 1 : 0,
      'sheetName': sheetName,
      'companyBrand': companyBrand,
      'sheetWidth': sheetWidth,
      'sheetLength': sheetLength,
      'sheetThickness': sheetThickness,
      'companyWarranty': companyWarranty,
      'channelBrand': channelBrand,
      'channelThickness': channelThickness,
    };
  }

  factory QuotationItem.fromMap(Map<String, dynamic> map) {
    final l = (map['length'] as num?)?.toDouble() ?? 0.0;
    final w = (map['width'] as num?)?.toDouble() ?? 0.0;
    final q = (map['quantity'] as num?)?.toDouble() ?? 0.0;
    final r = (map['rate'] as num?)?.toDouble() ?? 0.0;

    double areaVal = (map['area'] as num?)?.toDouble() ?? 0.0;
    if (areaVal <= 0 && l > 0 && w > 0) {
      areaVal = l * w * (q > 0 ? q : 1.0);
    }

    double amtVal = (map['amount'] as num?)?.toDouble() ?? 0.0;
    if (amtVal <= 0 && areaVal > 0 && r > 0) {
      amtVal = areaVal * r;
    }

    return QuotationItem(
      id: map['id'],
      quotationId: map['quotationId'],
      roomName: map['roomName'] ?? '',
      ceilingType: map['ceilingType'] ?? '',
      unit: map['unit'] ?? '',
      length: l,
      width: w,
      height: (map['height'] as num?)?.toDouble() ?? 0.0,
      quantity: q,
      area: areaVal,
      rate: r,
      amount: amtVal,
      heightExtra: (map['heightExtra'] as num?)?.toDouble() ?? 0.0,
      thickness: (map['thickness'] as num?)?.toDouble() ?? 0.0,
      brandName: map['brandName'],
      designName: map['designName'] ?? 'Standard Design',
      floor: map['floor'] ?? 'Ground Floor',
      roomNumber: map['roomNumber'] ?? '',
      colorPattern: map['colorPattern'] ?? 'Warm White (3000K)',
      isCeilingDesign: map['isCeilingDesign'] == 1 || map['isCeilingDesign'] == true,
      hasCentralDesign: map['hasCentralDesign'] == 1 || map['hasCentralDesign'] == true,
      centralArea: (map['centralArea'] as num?)?.toDouble() ?? 0.0,
      centralRate: (map['centralRate'] as num?)?.toDouble() ?? 0.0,
      centralLength: (map['centralLength'] as num?)?.toDouble() ?? 0.0,
      centralWidth: (map['centralWidth'] as num?)?.toDouble() ?? 0.0,
      centralQuantity: (map['centralQuantity'] as num?)?.toDouble() ?? 1.0,
      centralUnit: (map['centralUnit'] == null || map['centralUnit'] == 'SqFt') ? 'Meter' : map['centralUnit'],
      hasCove: map['hasCove'] == 1 || map['hasCove'] == true,
      coveRft: (map['coveRft'] as num?)?.toDouble() ?? 0.0,
      coveRate: (map['coveRate'] as num?)?.toDouble() ?? 0.0,
      coveLength: (map['coveLength'] as num?)?.toDouble() ?? 0.0,
      coveWidth: (map['coveWidth'] as num?)?.toDouble() ?? 0.0,
      coveQuantity: (map['coveQuantity'] as num?)?.toDouble() ?? 1.0,
      coveLength2: (map['coveLength2'] as num?)?.toDouble() ?? 0.0,
      coveWidth2: (map['coveWidth2'] as num?)?.toDouble() ?? 0.0,
      coveQuantity2: (map['coveQuantity2'] as num?)?.toDouble() ?? 1.0,
      coveUnit: (map['coveUnit'] == null || map['coveUnit'] == 'RFT') ? 'Meter' : map['coveUnit'],
      isHidden: map['isHidden'] == 1 || map['isHidden'] == true,
      isSelected: map['isSelected'] == null || map['isSelected'] == 1 || map['isSelected'] == true,
      sheetName: map['sheetName'],
      companyBrand: map['companyBrand'],
      sheetWidth: map['sheetWidth'],
      sheetLength: map['sheetLength'],
      sheetThickness: map['sheetThickness'],
      companyWarranty: map['companyWarranty'],
      channelBrand: map['channelBrand'],
      channelThickness: map['channelThickness'],
    );
  }
}

class PaymentRecord {
  final int? id;
  final int? quotationId;
  final String description;
  final String date;
  final double amount;

  PaymentRecord({
    this.id,
    this.quotationId,
    required this.description,
    required this.date,
    required this.amount,
  });

  Map<String, dynamic> toMap(int quotationId) {
    return {
      'id': id,
      'quotationId': quotationId,
      'description': description,
      'date': date,
      'amount': amount,
    };
  }

  factory PaymentRecord.fromMap(Map<String, dynamic> map) {
    return PaymentRecord(
      id: map['id'],
      quotationId: map['quotationId'],
      description: map['description'] ?? 'Payment',
      date: map['date'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
