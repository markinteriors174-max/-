import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/client_model.dart';
import 'offline_firestore_guard.dart';
import 'shared_firestore_streams.dart';

typedef ClientArrivalCallback = Future<void> Function(List<Client> clients, {bool forceWebSource});
typedef QueueArrivalCallback = Future<void> Function({
  required String uniqueKey,
  required String title,
  required String body,
  required String unitNumber,
  String photoSource,
});

class SiteArrivalCloudWatcher {
  static const List<String> _webCols = ['registrations', 'client_profiles', 'submissions', 'clientPortalSites'];

  static DateTime? _parseTs(dynamic val) {
    if (val is DateTime) return val;
    if (val is num) return DateTime.fromMillisecondsSinceEpoch(val.toInt());
    if (val is String) return DateTime.tryParse(val);
    try { return (val as dynamic).toDate() as DateTime; } catch (_) { return null; }
  }

  static List<StreamSubscription> attach({required ClientArrivalCallback onClients, required QueueArrivalCallback onQueueAlert}) {
    if (Firebase.apps.isEmpty) return const [];
    final subs = <StreamSubscription>[];
    for (final col in _webCols) {
      subs.add(SharedFirestoreStreams.collectionStream(col).listen((snap) {
        final docs = snap.docs.where((d) => d.data()['isDeleted'] != true).map((d) => Client.fromMap(d.data(), d.id)).toList();
        onClients(docs, forceWebSource: true);
      }, onError: (Object e) => OfflineFirestoreGuard.recordError('Arrival.$col', e)));
    }
    subs.add(SharedFirestoreStreams.collectionStream('client_activity').listen((snap) {
      final list = <Client>[];
      for (final d in snap.docs) {
        final m = d.data();
        final ev = (m['eventType'] ?? '').toString().toLowerCase();
        if (ev.contains('site_folder') || ev.contains('profile') || ev.contains('register')) {
          final merged = <String, dynamic>{if (m['data'] is Map) ...Map<String, dynamic>.from(m['data'] as Map), ...m};
          list.add(Client.fromMap(merged, (merged['unitNumber'] ?? merged['clientId'] ?? d.id).toString()));
        }
      }
      if (list.isNotEmpty) onClients(list, forceWebSource: true);
    }, onError: (Object e) => OfflineFirestoreGuard.recordError('Arrival.activity', e)));
    for (final qCol in const ['admin_push_queue', 'admin_alerts']) {
      var initialDone = false;
      subs.add(SharedFirestoreStreams.collectionStream(qCol).listen((snap) {
        final cutoff = DateTime.now().subtract(const Duration(minutes: 10));
        for (final ch in snap.docChanges) {
          if (ch.type != DocumentChangeType.added) continue;
          final m = ch.doc.data() ?? const <String, dynamic>{};
          if (m['isRead'] == true || m['read'] == true) continue;
          final ts = _parseTs(m['createdAt'] ?? m['timestamp']);
          if ((ts != null && ts.isBefore(cutoff)) || (ts == null && !initialDone)) continue;
          final title = (m['title'] ?? '').toString();
          final kind = '${title.toLowerCase()} ${(m['updateType'] ?? '').toString().toLowerCase()}';
          if (!kind.contains('profile') && !kind.contains('site')) continue;
          onQueueAlert(
            uniqueKey: (m['unitNumber'] ?? m['clientName'] ?? ch.doc.id).toString(),
            title: title.isNotEmpty ? title : 'New Website Profile',
            body: (m['body'] ?? m['details'] ?? 'Arrived in Site Folder').toString(),
            unitNumber: (m['unitNumber'] ?? '').toString(),
            photoSource: (m['photoUrl'] ?? m['photo'] ?? '').toString(),
          );
        }
        initialDone = true;
      }, onError: (Object e) => OfflineFirestoreGuard.recordError('Arrival.$qCol', e)));
    }
    return subs;
  }
}
