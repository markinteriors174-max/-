import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/models/quotation.dart';
import 'package:pcm_wayanad/screens/calculator/calculator_controller.dart';
import 'package:pcm_wayanad/screens/clients/helpers/site_quotation_hydrator.dart';
import 'package:pcm_wayanad/services/database_migration_helper.dart';
import 'package:pcm_wayanad/services/sqlite_row_sanitizer.dart';
import 'package:pcm_wayanad/services/web_quotation_cache_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Quotation.toMap encodes rateTiers as JSON String and matches migration schema columns', () {
    final q = Quotation(
      unitNumber: '# PCM-20261210-1330-V1',
      clientName: 'Engineer Biljo',
      clientPhone: '9876543210',
      clientLocation: 'Wayanad',
      date: '10-12-2026',
      totalAmount: 13000.0,
      paidAmount: 0.0,
      balanceAmount: 13000.0,
      rateTiers: [
        {'name': 'BASE', 'rate': 105.0, 'isSelected': true},
      ],
      items: const [],
    );

    final map = q.toMap();
    expect(map['rateTiers'], isA<String>());
    expect(DatabaseMigrationHelper.quotationsColumns.containsKey('rateTiers'), isTrue);
    expect(DatabaseMigrationHelper.quotationsColumns.containsKey('includeQualityInPdf'), isTrue);
    expect(DatabaseMigrationHelper.quotationItemsColumns.containsKey('isHidden'), isTrue);

    final decoded = Quotation.fromMap(map, const []);
    expect(decoded.rateTiers.length, equals(1));
    expect(decoded.rateTiers.first['name'], equals('BASE'));

    final sanitized = SqliteRowSanitizer.sanitize({
      'id': 5,
      'rateTiers': [
        {'showInPdf': true, 'rate': 70.0, 'name': 'BASE'},
      ],
      'includeWastage': true,
    }, forUpdate: true);
    expect(sanitized.containsKey('id'), isFalse);
    expect(sanitized['rateTiers'], isA<String>());
    expect(sanitized['includeWastage'], equals(1));
  });

  test('Quotation cloud map saves and restores rooms, totals, wastage, discount, and payments', () {
    final q = Quotation(
      unitNumber: '# PCM-20261210-1330-V1',
      clientName: 'Engineer Biljo',
      clientPhone: '9876543210',
      clientLocation: 'Kalpetta',
      date: '10-12-2026',
      totalAmount: 25000.0,
      paidAmount: 10000.0,
      balanceAmount: 15000.0,
      includeWastage: true,
      discount: 5.0,
      items: [
        QuotationItem(
          roomName: 'Living Hall',
          ceilingType: 'Gypsum Board',
          unit: 'Meter',
          length: 5.0,
          width: 4.0,
          height: 0.0,
          quantity: 1.0,
          area: 20.0,
          rate: 105.0,
          amount: 22604.4,
        ),
      ],
      payments: [PaymentRecord(description: 'Advance', amount: 10000.0, date: '10-12-2026')],
    );

    final cloud = q.toCloudMap();
    expect(cloud['siteId'], equals('PCM-20261210-1330-V1'));
    expect(cloud['totalContract'], equals(25000.0));
    expect(cloud['totalReceived'], equals(10000.0));
    expect((cloud['rooms'] as List).length, equals(1));

    final onlyRoomsCloud = Map<String, dynamic>.from(cloud)..remove('items');
    final restored = Quotation.fromCloudMap(onlyRoomsCloud);
    expect(restored.items.length, equals(1));
    expect(restored.items.first.roomName, equals('Living Hall'));
    expect(restored.includeWastage, isTrue);
    expect(restored.discount, equals(5.0));
    expect(restored.payments.length, equals(1));
  });

  test('SiteQuotationHydrator hydrates saved rooms into CalculatorController', () async {
    SharedPreferences.setMockInitialValues({});
    final saved = Quotation(
      unitNumber: '# PCM-20261210-1330-V1',
      clientName: 'Engineer Biljo',
      clientPhone: '9876543210',
      clientLocation: 'Wayanad',
      date: '10-12-2026',
      totalAmount: 22604.4,
      paidAmount: 5000.0,
      balanceAmount: 17604.4,
      includeWastage: true,
      discount: 4.0,
      items: [
        QuotationItem(
          roomName: 'Master Bedroom',
          ceilingType: 'Gypsum Board',
          unit: 'Meter',
          length: 4.0,
          width: 4.0,
          height: 0.0,
          quantity: 1.0,
          area: 16.0,
          rate: 105.0,
          amount: 18083.52,
        ),
      ],
      payments: [PaymentRecord(description: 'Booking Advance', amount: 5000.0, date: '10-12-2026')],
    );
    await WebQuotationCacheHelper.upsert(saved);

    final client = Client(
      id: 'PCM-20261210-1330-V1',
      clientName: 'Engineer Biljo',
      phoneNumber: '9876543210',
      siteLocation: 'Wayanad',
      unitNumber: '# PCM-20261210-1330-V1',
      clientSelfie: '',
      totalContractAmount: 22604.4,
      advanceReceived: 5000.0,
      totalLaborCost: 0.0,
      createdAt: DateTime(2026, 12, 10),
    );

    final hydrated = await SiteQuotationHydrator.hydrateForClient(client);
    expect(hydrated.items.length, equals(1));
    expect(hydrated.items.first.roomName, equals('Master Bedroom'));

    final ctrl = CalculatorController();
    ctrl.loadQuotationState(hydrated, force: true);
    expect(ctrl.currentItems.length, equals(1));
    expect(ctrl.includeWastage, isTrue);
    expect(ctrl.discountController.text, equals('4.0'));
    expect(ctrl.currentPayments.length, equals(1));
  });
}
