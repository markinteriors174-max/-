import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseMigrationHelper {
  static const Map<String, String> quotationsColumns = {
    'locationFolder': 'TEXT',
    'manualAmount': 'REAL DEFAULT 0',
    'manualWeight': 'REAL DEFAULT 0',
    'advancePayment': 'REAL DEFAULT 0',
    'includeWastage': 'INTEGER DEFAULT 0',
    'includeDigitalSignature': 'INTEGER DEFAULT 0',
    'includeBankDetails': 'INTEGER DEFAULT 1',
    'originalAmount': 'REAL',
    'revisionNote': 'TEXT',
    'globalMaterialCost': 'REAL DEFAULT 0',
    'globalMargin': 'REAL DEFAULT 0',
    'discount': 'REAL DEFAULT 0',
    'projectStatus': "TEXT DEFAULT 'Planning'",
    'approvalSignature': 'TEXT',
    'rateTiers': 'TEXT',
    'partnerName': 'TEXT',
    'partnerPhone': 'TEXT',
    'partnerLocation': 'TEXT',
    'sheetName': 'TEXT',
    'companyBrand': 'TEXT',
    'sheetWidth': 'TEXT',
    'sheetLength': 'TEXT',
    'sheetThickness': 'TEXT',
    'fireResistance': 'TEXT',
    'moistureResistance': 'TEXT',
    'qualitySummary': 'TEXT',
    'companyWarranty': 'TEXT',
    'isWaterproof': 'INTEGER DEFAULT 0',
    'isFireResistant': 'INTEGER DEFAULT 1',
    'channelBrand': 'TEXT',
    'channelWidth': 'TEXT',
    'channelLength': 'TEXT',
    'channelThickness': 'TEXT',
    'isChannelRustProof': 'INTEGER DEFAULT 1',
    'channelAntiRustStatus': 'TEXT',
    'channelBrandQuality': 'TEXT',
    'includeQualityInPdf': 'INTEGER DEFAULT 1',
    'isFinished': 'INTEGER DEFAULT 0',
    'finishedAt': 'TEXT',
    'isDeleted': 'INTEGER DEFAULT 0',
  };

  static const Map<String, String> quotationItemsColumns = {
    'floor': "TEXT DEFAULT 'Ground Floor'",
    'roomNumber': "TEXT DEFAULT ''",
    'colorPattern': "TEXT DEFAULT 'Warm White (3000K)'",
    'isCeilingDesign': 'INTEGER DEFAULT 0',
    'hasCentralDesign': 'INTEGER DEFAULT 0',
    'centralArea': 'REAL DEFAULT 0',
    'centralRate': 'REAL DEFAULT 0',
    'hasCove': 'INTEGER DEFAULT 0',
    'coveRft': 'REAL DEFAULT 0',
    'coveRate': 'REAL DEFAULT 0',
    'coveLength': 'REAL DEFAULT 0',
    'coveWidth': 'REAL DEFAULT 0',
    'coveQuantity': 'REAL DEFAULT 1',
    'coveLength2': 'REAL DEFAULT 0',
    'coveWidth2': 'REAL DEFAULT 0',
    'coveQuantity2': 'REAL DEFAULT 1',
    'centralLength': 'REAL DEFAULT 0',
    'centralWidth': 'REAL DEFAULT 0',
    'centralQuantity': 'REAL DEFAULT 1',
    'centralUnit': "TEXT DEFAULT 'SqFt'",
    'coveUnit': "TEXT DEFAULT 'RFT'",
    'isHidden': 'INTEGER DEFAULT 0',
    'isSelected': 'INTEGER DEFAULT 1',
    'sheetName': 'TEXT',
    'companyBrand': 'TEXT',
    'sheetWidth': 'TEXT',
    'sheetLength': 'TEXT',
    'sheetThickness': 'TEXT',
    'companyWarranty': 'TEXT',
    'channelBrand': 'TEXT',
    'channelThickness': 'TEXT',
  };

  static Future<void> ensureColumns(DatabaseExecutor db) async {
    await _ensureTableColumns(db, 'quotations', quotationsColumns);
    await _ensureTableColumns(db, 'quotation_items', quotationItemsColumns);
  }

  static Future<void> _ensureTableColumns(
    DatabaseExecutor db,
    String table,
    Map<String, String> columns,
  ) async {
    final info = await db.rawQuery('PRAGMA table_info($table)');
    final existing = info.map((r) => (r['name'] ?? '').toString().toLowerCase()).toSet();
    for (final entry in columns.entries) {
      if (existing.contains(entry.key.toLowerCase())) continue;
      try {
        await db.execute('ALTER TABLE $table ADD COLUMN ${entry.key} ${entry.value}');
      } catch (e) {
        debugPrint('Migration $table.${entry.key} notice: $e');
      }
    }
  }
}
