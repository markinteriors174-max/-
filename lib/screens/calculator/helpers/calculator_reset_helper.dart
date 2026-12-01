import '../calculator_controller.dart';
import '../../../models/quotation.dart';

class CalculatorResetHelper {
  static void resetInputs(CalculatorController ctrl) {
    ctrl.lengthController.clear(); 
    ctrl.widthController.clear(); 
    ctrl.heightController.clear(); 
    ctrl.thicknessController.clear(); 
    ctrl.areaController.clear(); 
    ctrl.brandController.clear(); 
    ctrl.roomController.clear(); 
    ctrl.selectedRoom = null;
    ctrl.designController.clear();
    ctrl.quantityController.text = '1'; 
    ctrl.unit = 'Meter';
    ctrl.rateController.text = '105.0';
    ctrl.centralAreaController.clear();
    ctrl.centralRateController.text = '105.0';
    ctrl.centralLengthController.clear();
    ctrl.centralWidthController.clear();
    ctrl.centralQuantityController.text = '1';
    ctrl.centralUnit = 'Meter';
    ctrl.customCenterRateController.text = '105.0';
    ctrl.customCenterUnit = 'Meter';
    ctrl.customCenterIncludeCircleArea = false;
    ctrl.coveRftController.clear();
    ctrl.coveRateController.text = '105.0';
    ctrl.isCoveRateCustomized = false;
    ctrl.coveLengthController.clear();
    ctrl.coveWidthController.clear();
    ctrl.coveQuantityController.text = '1';
    ctrl.coveLength2Controller.clear();
    ctrl.coveWidth2Controller.clear();
    ctrl.coveQuantity2Controller.text = '1';
    ctrl.coveUnit = 'Meter';
    ctrl.isCeilingDesign = true;
    ctrl.hasCentralDesign = false;
    ctrl.hasCove = false;
    ctrl.livePreviewAmount = 0; 
    ctrl.livePreviewAreaSqFt = 0;
    ctrl.livePreviewMainAreaSqFt = 0;
    ctrl.lastLength = '';
    ctrl.lastWidth = '';
    ctrl.extraPlainRows.clear();
    ctrl.extraCentralRows.clear();
    ctrl.extraCustomCentralRows.clear();
    ctrl.extraCoveRows.clear();
    ctrl.notifyUI();
    ctrl.triggerAutoSave();
  }

  static void loadItemIntoControllers(CalculatorController ctrl, QuotationItem item) {
    ctrl.extraCentralRows.clear();
    ctrl.extraCoveRows.clear();
    ctrl.selectedRoom = ctrl.rooms.contains(item.roomName) ? item.roomName : 'Other';
    if (ctrl.selectedRoom == 'Other') ctrl.roomController.text = item.roomName;
    if (item.floor.isNotEmpty) ctrl.selectedFloor = item.floor;
    if (item.roomNumber.isNotEmpty) ctrl.roomNumberController.text = item.roomNumber;
    if (item.colorPattern.isNotEmpty) ctrl.selectedColorPattern = item.colorPattern;
    
    String ceilingType = item.ceilingType;
    if (ceilingType.toLowerCase() == 'gypsum' || ceilingType.toLowerCase() == 'gypsum board') {
      ceilingType = 'Gypsum Board';
    }
    if (ceilingType.toLowerCase() == 'pvc ceiling' || ceilingType.toLowerCase() == 'pvc board') {
      ceilingType = 'PVC Board';
    }
    
    ctrl.selectedCeilingType = ceilingType;
    if (ctrl.selectedCeilingType != null && ctrl.brandsMap.containsKey(ctrl.selectedCeilingType)) {
      ctrl.selectedBrand = ctrl.brandsMap[ctrl.selectedCeilingType]!.contains(item.brandName) ? item.brandName : 'Other';
    } else {
      ctrl.selectedBrand = 'Other';
    }
    if (ctrl.selectedBrand == 'Other') ctrl.brandController.text = item.brandName ?? '';

    ctrl.selectedDesign = ctrl.designTypes.contains(item.designName) ? item.designName : 'Other';
    if (ctrl.selectedDesign == 'Other') ctrl.designController.text = item.designName;

    ctrl.unit = item.unit.isNotEmpty ? item.unit : 'Meter';
    ctrl.lengthController.text = (item.isCeilingDesign && item.length > 0) ? item.length.toString() : '';
    ctrl.widthController.text = (item.isCeilingDesign && item.width > 0) ? item.width.toString() : '';
    ctrl.heightController.text = item.height > 0 ? item.height.toString() : '';
    ctrl.thicknessController.text = item.thickness > 0 ? item.thickness.toString() : '';
    ctrl.quantityController.text = item.quantity > 0 ? item.quantity.toString() : '1';
    ctrl.rateController.text = item.rate > 0 ? item.rate.toString() : '';
    
    ctrl.isCeilingDesign = item.isCeilingDesign || item.hasCentralDesign || item.hasCove;
    ctrl.hasCentralDesign = false;
    ctrl.hasCove = false;
    ctrl.isPlainCeilingOn = false;
    ctrl.isCoveCeilingOn = false;
    ctrl.isCenterCeilingOn = false;

    final dName = item.designName.toLowerCase();
    final isCenterDesign = item.hasCentralDesign || dName.contains('center') || dName.contains('square') || dName.contains('round') || dName.contains('circle');

    if (item.hasCove || dName.contains('cove')) {
      ctrl.hasCove = true;
      ctrl.isCoveCeilingOn = true;
    } else if (isCenterDesign) {
      ctrl.hasCentralDesign = true;
      ctrl.isCenterCeilingOn = true;
      if (dName.contains('round') || dName.contains('curve') || dName.contains('custom') || dName.contains('circle') || dName.contains('radius')) {
        ctrl.activeCenterType = 'Custom Center';
      } else {
        ctrl.activeCenterType = 'Standard (Center)';
      }
    } else {
      ctrl.isPlainCeilingOn = true;
      ctrl.isCeilingDesign = item.isCeilingDesign;
    }
    
    double centralL = item.centralLength > 0 ? item.centralLength : item.length;
    double centralW = item.centralWidth > 0 ? item.centralWidth : item.width;
    double centralQ = item.centralQuantity > 0 ? item.centralQuantity : (item.quantity > 0 ? item.quantity : 1.0);

    String sanitizeUnit(String rawUnit, String fallback) {
      if (rawUnit.trim().isEmpty) return fallback;
      final u = rawUnit.trim().toLowerCase();
      if (u.contains('meter') || u == 'sqm' || u == 'm' || u == 'rmt') return 'Meter';
      if (u.contains('feet') || u == 'sqft' || u == 'ft' || u == 'rft') return 'Feet';
      if (u == 'cm') return 'CM';
      if (u == 'mm') return 'MM';
      if (u.contains('inch') || u == 'in') return 'Inches';
      return fallback;
    }

    final sanitizedUnit = sanitizeUnit(item.unit, 'Meter');
    final sanitizedCentralUnit = sanitizeUnit(item.centralUnit, sanitizedUnit);
    final sanitizedCoveUnit = sanitizeUnit(item.coveUnit, sanitizedUnit);

    if (ctrl.activeCenterType == 'Custom Center') {
      ctrl.customCenterLengthController.text = centralL > 0 ? (centralL == centralL.roundToDouble() ? centralL.toInt().toString() : centralL.toString()) : '';
      ctrl.customCenterWidthController.text = centralW > 0 ? (centralW == centralW.roundToDouble() ? centralW.toInt().toString() : centralW.toString()) : '';
      ctrl.customCenterAreaController.text = item.centralArea > 0 ? item.centralArea.toString() : '';
      ctrl.customCenterRateController.text = item.rate > 0 ? item.rate.toString() : '';
      ctrl.customCenterQuantityController.text = centralQ > 0 ? (centralQ == centralQ.roundToDouble() ? centralQ.toInt().toString() : centralQ.toString()) : '1';
      ctrl.customCenterUnit = sanitizedCentralUnit;
    } else {
      ctrl.centralLengthController.text = centralL > 0 ? (centralL == centralL.roundToDouble() ? centralL.toInt().toString() : centralL.toString()) : '';
      ctrl.centralWidthController.text = centralW > 0 ? (centralW == centralW.roundToDouble() ? centralW.toInt().toString() : centralW.toString()) : '';
      ctrl.centralAreaController.text = item.centralArea > 0 ? item.centralArea.toString() : '';
      ctrl.centralRateController.text = item.rate > 0 ? item.rate.toString() : '';
      ctrl.centralQuantityController.text = centralQ > 0 ? (centralQ == centralQ.roundToDouble() ? centralQ.toInt().toString() : centralQ.toString()) : '1';
      ctrl.centralUnit = sanitizedCentralUnit;
    }
    ctrl.customCenterUnit = sanitizedCentralUnit;
    
    ctrl.hasCove = item.hasCove;
    double coveL = item.coveLength > 0 ? item.coveLength : item.length;
    double coveW = item.coveLength2 > 0 ? item.coveLength2 : item.width;
    
    ctrl.coveLengthController.text = coveL > 0 ? (coveL == coveL.roundToDouble() ? coveL.toInt().toString() : coveL.toString()) : '';
    ctrl.coveLength2Controller.text = coveW > 0 ? (coveW == coveW.roundToDouble() ? coveW.toInt().toString() : coveW.toString()) : '';
    ctrl.coveWidthController.text = item.coveWidth > 0 ? (item.coveWidth == item.coveWidth.roundToDouble() ? item.coveWidth.toInt().toString() : item.coveWidth.toString()) : '';
    ctrl.coveRftController.text = item.coveRft > 0 ? item.coveRft.toString() : '';
    ctrl.coveRateController.text = item.coveRate > 0 ? item.coveRate.toString() : '';
    ctrl.isCoveRateCustomized = item.coveRate > 0 && item.rate > 0 && item.coveRate != item.rate;
    ctrl.coveQuantityController.text = item.coveQuantity > 0 ? item.coveQuantity.toString() : '1';
    ctrl.coveWidth2Controller.text = item.coveWidth2 > 0 ? item.coveWidth2.toString() : '';
    ctrl.coveQuantity2Controller.text = item.coveQuantity2 > 0 ? item.coveQuantity2.toString() : '1';
    ctrl.coveUnit = sanitizedCoveUnit;
    
    bool isAreaUnit = item.unit == 'SqFt' || item.unit == 'SqM' || item.unit == 'Meters' || item.unit == 'Meter' || item.unit == 'Inches' || item.unit == 'mm' || item.unit == 'Feet' || item.unit == 'CM' || item.unit == 'cm';
    double expectedCeilingArea = item.isCeilingDesign ? (isAreaUnit ? (item.length * item.width) : item.length) : 0.0;
    double reconstructedCeilingArea = (item.area / item.quantity) - item.coveRft - item.centralArea;
    if ((reconstructedCeilingArea - expectedCeilingArea).abs() > 0.01) {
       ctrl.areaController.text = reconstructedCeilingArea.toStringAsFixed(2);
    } else {
       ctrl.areaController.text = '';
    }
    
    ctrl.lastLength = item.length > 0 ? item.length.toString() : '';
    ctrl.lastWidth = item.width > 0 ? item.width.toString() : '';
    
    ctrl.updateLivePreview();
    ctrl.notifyUI();
  }

  static void loadQuotationQualityIntoControllers(CalculatorController ctrl, Quotation q) {
    ctrl.activeSheetName = q.sheetName ?? 'Gypsum Board';
    ctrl.activeCompanyBrand = q.companyBrand ?? 'PCM WAYANAD';
    ctrl.activeSheetWidth = q.sheetWidth ?? '4 Ft';
    ctrl.activeSheetLength = q.sheetLength ?? '6 Ft';
    ctrl.activeSheetThickness = q.sheetThickness ?? '12 mm';
    ctrl.activeFireResistance = q.fireResistance ?? 'Class A / Non-combustible core (30–60 min fire rating)';
    ctrl.activeMoistureResistance = q.moistureResistance ?? '15–20% Standard (MR Green Board variant up to 85%)';
    ctrl.activeCompanyWarranty = q.companyWarranty ?? '10 Years Manufacturer Warranty (Indoor Conditions)';
    ctrl.activeQualitySummary = q.qualitySummary ?? 'Smooth seamless joint finish, thermal & acoustic insulation, crack-free ceiling finish.';
    ctrl.activeIsWaterproof = q.isWaterproof;
    ctrl.activeIsFireResistant = q.isFireResistant;

    ctrl.activeChannelBrand = q.channelBrand ?? 'Gyproc Ultra';
    ctrl.activeChannelWidth = q.channelWidth ?? '80 mm';
    ctrl.activeChannelLength = q.channelLength ?? '12 Ft (3600 mm)';
    ctrl.activeChannelThickness = q.channelThickness ?? '0.50 mm (26 Gauge)';
    ctrl.activeIsChannelRustProof = q.isChannelRustProof;
    ctrl.activeChannelAntiRustStatus = q.channelAntiRustStatus ?? 'Rust-Proof — Heavy Galvanized Zinc Coating (തുരുമ്പ് പിടിക്കാത്തത്)';
    ctrl.activeChannelBrandQuality = q.channelBrandQuality ?? 'Saint-Gobain Gyproc Ultra high-tensile galvanized steel framing, zero bending/sagging, 100% anti-rust zinc coating.';
    ctrl.includeQualityInPdf = q.includeQualityInPdf;
  }
}
