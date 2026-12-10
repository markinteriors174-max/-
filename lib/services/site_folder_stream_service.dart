import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/client_model.dart';
import '../models/quotation.dart';
import 'offline_firestore_guard.dart';
import 'quotation_db_service.dart';
import 'shared_firestore_streams.dart';
import 'site_folder_merge_helper.dart';
import 'web_quotation_cache_helper.dart';

class SiteFolderStreamService {
  static final SiteFolderStreamService instance = SiteFolderStreamService._init();
  SiteFolderStreamService._init() {
    _controller = StreamController<List<Client>>.broadcast(
      onListen: _onListen,
      onCancel: _onCancel,
    );
  }

  static const List<String> _collections = [
    'registrations',
    'clients',
    'quotations',
    'projects',
    'client_profiles',
    'submissions',
  ];

  late final StreamController<List<Client>> _controller;
  final Map<String, QuerySnapshot<Map<String, dynamic>>?> _snapshots = {};
  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>> _subs = [];
  List<Client> _latestClients = const [];
  List<Quotation> _localQuotations = const [];
  final Set<String> _deletedUnits = {};
  bool _isRefreshing = false;
  DateTime? _lastCloudRefreshAt;
  int _generation = 0;

  Stream<List<Client>> get stream => _controller.stream;

  void _onListen() {
    if (_latestClients.isNotEmpty && !_controller.isClosed) {
      Future.microtask(() {
        if (!_controller.isClosed && _controller.hasListener) {
          _controller.add(_latestClients);
        }
      });
    }
    _attachSubscriptions();
    _loadLocalCacheThenRefresh();
  }

  void _attachSubscriptions() {
    if (_subs.isNotEmpty) return;
    for (final col in _collections) {
      final cached = SharedFirestoreStreams.latestSnapshot(col);
      if (cached != null) _snapshots[col] = cached;

      final sub = SharedFirestoreStreams.collectionStream(col).listen(
        (snap) {
          _snapshots[col] = snap;
          _emitMerged();
        },
        onError: (Object err) {
          debugPrint('SiteFolderStream ($col) notice: $err');
        },
      );
      _subs.add(sub);
    }
  }

  Future<void> _loadLocalCacheThenRefresh() async {
    final gen = _generation;
    try {
      final cachedClients = await SiteFolderMergeHelper.loadCachedClients();
      _localQuotations = kIsWeb
          ? await WebQuotationCacheHelper.loadAll()
          : await QuotationDbService.instance.getQuotations();
      if (gen != _generation || _controller.isClosed || !_controller.hasListener) return;

      if (_snapshots.isEmpty && (cachedClients.isNotEmpty || _localQuotations.isNotEmpty)) {
        final Map<String, Client> seeded = {};
        for (final c in cachedClients) {
          SiteFolderMergeHelper.mergeClient(seeded, c, c.id);
        }
        SiteFolderMergeHelper.mergeLocalQuotations(seeded, _localQuotations);
        final list = seeded.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _latestClients = list;
        _controller.add(list);
      } else {
        _emitMerged();
      }
    } catch (e) {
      debugPrint('SiteFolder local seed notice: $e');
    }
    await refreshFromCloud();
  }

  Future<void> refreshFromCloud({bool force = false}) async {
    if (_isRefreshing) return;
    if (!OfflineFirestoreGuard.shouldAttemptCloud()) return;
    if (!force && _lastCloudRefreshAt != null && DateTime.now().difference(_lastCloudRefreshAt!).inSeconds < 12) {
      return;
    }
    _isRefreshing = true;
    _lastCloudRefreshAt = DateTime.now();
    final gen = _generation;
    try {
      _localQuotations = kIsWeb
          ? await WebQuotationCacheHelper.loadAll()
          : await QuotationDbService.instance.getQuotations();

      await Future.wait(_collections.map((col) async {
        final snap = await _safeFetch(col);
        if (snap != null && gen == _generation) {
          _snapshots[col] = snap;
        }
      }));

      if (gen == _generation) _emitMerged();
    } catch (e) {
      OfflineFirestoreGuard.recordError('SiteFolderRefresh', e);
    } finally {
      _isRefreshing = false;
    }
  }

  Future<QuerySnapshot<Map<String, dynamic>>?> _safeFetch(String col) async {
    if (!OfflineFirestoreGuard.shouldAttemptCloud()) {
      return _snapshots[col] ?? SharedFirestoreStreams.latestSnapshot(col);
    }
    try {
      final options = kIsWeb
          ? const GetOptions(source: Source.server)
          : const GetOptions(source: Source.serverAndCache);
      final snap = await FirebaseFirestore.instance
          .collection(col)
          .get(options)
          .timeout(const Duration(seconds: 6));
      OfflineFirestoreGuard.recordSuccess();
      return snap;
    } catch (e) {
      OfflineFirestoreGuard.recordError('SiteFolderFetch:$col', e);
      return _snapshots[col] ?? SharedFirestoreStreams.latestSnapshot(col);
    }
  }

  void invalidateDeletedUnit(String unitNumber) {
    final norm = _normKey(unitNumber);
    if (norm.isNotEmpty) _deletedUnits.add(norm);
    _latestClients = _latestClients.where((c) => _normKey(c.unitNumber) != norm && _normKey(c.id) != norm).toList();
    if (!_controller.isClosed && _controller.hasListener) {
      _controller.add(_latestClients);
    }
    SiteFolderMergeHelper.saveCachedClients(_latestClients);
  }

  static String _normKey(String raw) => raw.replaceAll('#', '').replaceAll(RegExp(r'^PCM-', caseSensitive: false), '').trim().toLowerCase();

  void _emitMerged() {
    if (_controller.isClosed) return;
    final deleted = Set<String>.from(_deletedUnits);
    for (final col in _collections) {
      final snap = _snapshots[col];
      if (snap == null) continue;
      for (final doc in snap.docs) {
        final data = doc.data();
        if (data['isDeleted'] == true || data['is_deleted'] == true) {
          final u = (data['unitNumber'] ?? data['unit_number'] ?? doc.id).toString();
          deleted.add(_normKey(u));
          deleted.add(_normKey(doc.id));
        }
      }
    }

    final Map<String, Client> merged = {};
    SiteFolderMergeHelper.mergeSnapshot(merged, _snapshots['registrations']);
    SiteFolderMergeHelper.mergeSnapshot(merged, _snapshots['clients']);
    SiteFolderMergeHelper.mergeSnapshot(merged, _snapshots['quotations'], preferFinancial: true);
    SiteFolderMergeHelper.mergeSnapshot(merged, _snapshots['projects']);
    SiteFolderMergeHelper.mergeSnapshot(merged, _snapshots['client_profiles']);
    SiteFolderMergeHelper.mergeSnapshot(merged, _snapshots['submissions']);

    final activeLocal = _localQuotations.where((q) {
      final uKey = _normKey(q.unitNumber);
      return uKey.isEmpty || !deleted.contains(uKey);
    }).toList();
    SiteFolderMergeHelper.mergeLocalQuotations(merged, activeLocal);

    final list = merged.values.where((c) {
      return !deleted.contains(_normKey(c.unitNumber)) && !deleted.contains(_normKey(c.id));
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _latestClients = list;
    if (_controller.hasListener) _controller.add(list);
    if (list.isNotEmpty) SiteFolderMergeHelper.saveCachedClients(list);
  }

  Future<void> _onCancel() async {
    _generation++;
    final pending = List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>>.from(_subs);
    _subs.clear();
    for (final s in pending) {
      await s.cancel();
    }
  }
}
