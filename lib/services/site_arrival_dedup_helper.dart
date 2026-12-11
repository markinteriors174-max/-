import '../models/client_model.dart';
import 'client_service.dart';

class SiteArrivalDedupHelper {
  static String canonicalKey(Client c) {
    final raw = c.unitNumber.trim().isNotEmpty ? c.unitNumber : c.id;
    var clean = ClientService.normalizeUnitNumber(raw).trim();
    clean = clean.replaceAll('#', '').replaceAll(RegExp(r'^(pcm-|reg_|unit-)', caseSensitive: false), '').trim().toLowerCase();
    if (clean.isNotEmpty) return clean;
    final digits = c.phoneNumber.replaceAll(RegExp(r'\D'), '');
    final phone = digits.length >= 10 ? digits.substring(digits.length - 10) : digits;
    return '${c.clientName.trim().toUpperCase()}_$phone';
  }

  static String canonicalFromRaw(String raw) {
    var clean = ClientService.normalizeUnitNumber(raw).trim();
    clean = clean.replaceAll('#', '').replaceAll(RegExp(r'^(pcm-|reg_|unit-)', caseSensitive: false), '').trim().toLowerCase();
    return clean;
  }

  static bool isIncompleteProfile(Client c) {
    final upper = c.clientName.trim().toUpperCase();
    final draftName = upper.isEmpty || upper == 'SITE DRAFT' || upper == 'PCM SITE' || upper == 'PCM SITE DRAFT' || upper == 'PCM USER';
    final digits = c.phoneNumber.replaceAll(RegExp(r'\D'), '');
    return draftName && digits.isEmpty;
  }

  static bool isFreshArrival(Client c, {required bool forceWebSource, required DateTime now}) {
    final cutoff = now.subtract(const Duration(minutes: 10));
    if (c.createdAt.isBefore(cutoff)) return false;
    return forceWebSource || c.unitNumber.toUpperCase().contains('SESSION') || !isIncompleteProfile(c);
  }

  static String displaySiteId(Client c) {
    if (c.unitNumber.trim().isNotEmpty) return c.unitNumber.trim();
    return ClientService.normalizeUnitNumber(c.id);
  }

  static String formatTitle(Client c) {
    final name = c.clientName.trim().isNotEmpty ? c.clientName.trim() : 'Website Client';
    return 'New Website Profile: $name';
  }

  static String formatBody(Client c) {
    final phone = c.phoneNumber.trim().isNotEmpty ? c.phoneNumber.trim() : 'No Phone';
    final loc = c.siteLocation.trim();
    final folder = c.projectType.trim().isNotEmpty ? '${c.projectType.trim()} Site Folder' : 'Site Folder';
    final siteId = displaySiteId(c);
    final parts = <String>[
      'Ph: $phone',
      if (loc.isNotEmpty) loc,
      folder,
      if (siteId.isNotEmpty) '($siteId)',
    ];
    return parts.join(' • ');
  }
}
