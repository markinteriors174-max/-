import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/screens/clients/helpers/materials/site_material_item.dart';
import 'package:pcm_wayanad/screens/clients/widgets/materials/site_material_catalog_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SiteMaterialCatalogHelper loads DISPATCH LIST categories and items', () {
    final catalog = SiteMaterialCatalogHelper.getFallbackCatalog();

    expect(catalog.keys, contains('Gypsum Board Ceiling'));
    expect(catalog.keys, contains('PVC Ceiling (Gypsum Channel Frame Setup)'));
    expect(catalog.keys, contains('Grid Ceiling (2x2 Framework)'));
    expect(catalog.keys, contains('Partition Work (Drywall / Framing)'));
    expect(catalog.keys, contains('Louver Panels'));

    final gypsumItems = catalog['Gypsum Board Ceiling']!;
    expect(gypsumItems.any((i) => i['name'] == 'Gypsum Board (12 mm - 6x4 Ft)'), isTrue);
  });

  test('SiteMaterialCatalogHelper normalizes unit strings accurately', () {
    expect(SiteMaterialCatalogHelper.normalizeUnit('Nos'), equals('Nos'));
    expect(SiteMaterialCatalogHelper.normalizeUnit('Box'), equals('Boxes'));
    expect(SiteMaterialCatalogHelper.normalizeUnit('Bags'), equals('Bags'));
    expect(SiteMaterialCatalogHelper.normalizeUnit('Roll'), equals('Rolls'));
    expect(SiteMaterialCatalogHelper.normalizeUnit('Packet'), equals('Packets'));
  });

  test('SiteMaterialItem calculates unitPrice and totalCost accurately', () {
    final item = SiteMaterialItem(
      id: 'm1',
      name: 'Gypsum Board (12 mm - 6x4 Ft)',
      orderedQty: 50,
      deliveredQty: 50,
      returnedQty: 5,
      unit: 'Sheets',
      unitPrice: 750.0,
      date: '2026-12-18',
    );

    expect(item.netUsedQty, equals(45.0)); // 50 - 5
    expect(item.totalCost, equals(33750.0)); // 45 * 750

    final map = item.toMap();
    expect(map['unitPrice'], equals(750.0));
    expect(map['totalCost'], equals(33750.0));

    final restored = SiteMaterialItem.fromMap(map);
    expect(restored.unitPrice, equals(750.0));
    expect(restored.totalCost, equals(33750.0));
  });
}
