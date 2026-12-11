import 'package:flutter/material.dart';
import 'brand_picker_sheet.dart';

class BrandSelectorHelper {
  static Future<String?> showBrandPicker(
    BuildContext context, {
    required String title,
    required List<String> brands,
    String? currentBrand,
    bool isChannel = false,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BrandPickerSheet(
        title: title,
        brands: brands,
        currentBrand: currentBrand,
        isChannel: isChannel,
      ),
    );
  }
}
