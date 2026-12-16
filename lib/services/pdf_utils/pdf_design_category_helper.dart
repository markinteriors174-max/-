import '../../../models/quotation.dart';

class PdfDesignCategoryHelper {
  static String getDesignCategory(QuotationItem item) {
    final name = item.designName.toLowerCase();
    if (name.contains('curtain') || item.designName == 'Curtain Box') {
      return 'Curtain Box';
    } else if (item.hasCove || name.contains('cove')) {
      return 'Cove Design';
    } else if (item.hasCentralDesign || name.contains('center')) {
      if (name.contains('round') || name.contains('curve') || name.contains('custom') || name.contains('circle') || name.contains('radius')) {
        return 'Round Design';
      } else {
        return 'Center Design';
      }
    } else {
      return 'Plain Design';
    }
  }
}
