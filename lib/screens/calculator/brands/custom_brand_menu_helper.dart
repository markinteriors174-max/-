import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../services/brand_service.dart';
import '../../../theme/app_theme.dart';

class CustomBrandMenuHelper {
  static const String addSentinel = '__PCM_ADD_BRAND__';
  @visibleForTesting
  static bool? debugForceWebDesktop;

  static bool get isWebOrDesktop =>
      debugForceWebDesktop ??
      (kIsWeb || (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS));

  static Future<List<String>> mergedBrands({required List<String> base, required bool isChannel}) async {
    await BrandService.instance.loadBrands();
    final custom = isChannel ? BrandService.instance.customChannelBrands : BrandService.instance.customBoardBrands;
    return <String>{...base, ...custom}.where((b) => b.trim().isNotEmpty).toList();
  }

  static Future<String?> promptAndSaveCustomBrand(BuildContext context, {required bool isChannel}) async {
    final ctrl = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Row(children: [
          Icon(isChannel ? Icons.architecture : Icons.layers, color: AppColors.primaryButton, size: 20),
          const SizedBox(width: 8),
          Flexible(child: Text(isChannel ? 'Add Channel Brand' : 'Add Board Brand', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900))),
        ]),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(
            labelText: isChannel ? 'Custom Channel Brand' : 'Custom Board Brand',
            hintText: isChannel ? 'e.g. JSW Steel' : 'e.g. Elephant Board',
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryButton, foregroundColor: Colors.white),
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isNotEmpty) Navigator.pop(ctx, name);
            },
            child: const Text('ADD BRAND'),
          ),
        ],
      ),
    );
    if (added != null && added.trim().isNotEmpty) {
      await BrandService.instance.addBrand(brandName: added.trim(), isChannel: isChannel);
      return added.trim();
    }
    return null;
  }
}
