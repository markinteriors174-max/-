import '../../../models/quotation.dart';

class QuotationComparisonHelper {
  /// Returns `true` if there is ANY difference (even a 1-paisa amount delta or any field change)
  /// between `current` and `latest`. Returns `false` if exact same.
  static bool hasDifference(Quotation current, Quotation latest) {
    // 1. Amount & Financial Checks (down to every 1-paisa decimal difference)
    final currentAmount = current.manualAmount > 0 ? current.manualAmount : current.totalAmount;
    final latestAmount = latest.manualAmount > 0 ? latest.manualAmount : latest.totalAmount;
    if ((currentAmount - latestAmount).abs() > 0.001) return true;

    if ((current.totalAmount - latest.totalAmount).abs() > 0.001) return true;
    if ((current.paidAmount - latest.paidAmount).abs() > 0.001) return true;
    if ((current.balanceAmount - latest.balanceAmount).abs() > 0.001) return true;
    if ((current.discount - latest.discount).abs() > 0.001) return true;
    if (current.includeWastage != latest.includeWastage) return true;

    // 2. Client & Header Details
    if (current.clientName.trim() != latest.clientName.trim()) return true;
    if (current.clientPhone.trim() != latest.clientPhone.trim()) return true;
    if (current.clientLocation.trim() != latest.clientLocation.trim()) return true;

    // 3. Sheet & Channel Quality Settings & PDF Toggle
    if (current.includeQualityInPdf != latest.includeQualityInPdf) return true;
    if (current.sheetName != latest.sheetName) return true;
    if (current.companyBrand != latest.companyBrand) return true;
    if (current.sheetWidth != latest.sheetWidth) return true;
    if (current.sheetLength != latest.sheetLength) return true;
    if (current.sheetThickness != latest.sheetThickness) return true;
    if (current.isWaterproof != latest.isWaterproof) return true;
    if (current.isFireResistant != latest.isFireResistant) return true;
    if (current.channelBrand != latest.channelBrand) return true;
    if (current.channelWidth != latest.channelWidth) return true;
    if (current.channelLength != latest.channelLength) return true;
    if (current.channelThickness != latest.channelThickness) return true;
    if (current.isChannelRustProof != latest.isChannelRustProof) return true;

    // 4. Room Items & Measurements Deep Comparison
    if (current.items.length != latest.items.length) return true;
    for (int i = 0; i < current.items.length; i++) {
      final cItem = current.items[i];
      final lItem = latest.items[i];

      if (cItem.roomName.trim() != lItem.roomName.trim()) return true;
      if (cItem.ceilingType.trim() != lItem.ceilingType.trim()) return true;
      if (cItem.unit != lItem.unit) return true;
      if ((cItem.length - lItem.length).abs() > 0.001) return true;
      if ((cItem.width - lItem.width).abs() > 0.001) return true;
      if ((cItem.area - lItem.area).abs() > 0.001) return true;
      if ((cItem.rate - lItem.rate).abs() > 0.001) return true;
      if ((cItem.amount - lItem.amount).abs() > 0.001) return true;
      if (cItem.quantity != lItem.quantity) return true;
      if (cItem.hasCove != lItem.hasCove) return true;
      if ((cItem.coveRft - lItem.coveRft).abs() > 0.001) return true;
      if (cItem.hasCentralDesign != lItem.hasCentralDesign) return true;
      if ((cItem.centralArea - lItem.centralArea).abs() > 0.001) return true;

      // Room-level Quality
      if (cItem.sheetName != lItem.sheetName) return true;
      if (cItem.companyBrand != lItem.companyBrand) return true;
      if (cItem.channelBrand != lItem.channelBrand) return true;
    }

    // 5. Payment Records
    if (current.payments.length != latest.payments.length) return true;
    for (int i = 0; i < current.payments.length; i++) {
      final cPay = current.payments[i];
      final lPay = latest.payments[i];
      if ((cPay.amount - lPay.amount).abs() > 0.001) return true;
      if (cPay.description != lPay.description) return true;
    }

    // Zero difference found across all fields
    return false;
  }
}
