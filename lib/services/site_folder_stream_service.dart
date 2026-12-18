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
  List<Client> get currentClients => List.unmodifiable(_latestClients);

  void _onListen() {
    if (_latestClients.isNotEmpty && !_controller.isClosed) {
      _controller.add(_latestClients);
    }

    SiteFolderMergeHelper.loadCachedClients().then((cached) {
      if (cached.isNotEmpty && !_controller.isClosed && _latestClients.isEmpty) {
        final Map<String, Client> seeded = {};
        for (final c in cached) {
          SiteFolderMergeHelper.mergeClient(seeded, c, c.id);
        }
        final list = seeded.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _latestClients = list;
        if (!_controller.isClosed && _controller.hasListener) {
          _controller.add(list);
        }
      }
    }).catchError((e) {
      debugPrint('Local cache seed notice: $e');
    });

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

  static Set<String> _buildKeys(String raw) {
    if (raw.trim().isEmpty) return const {};
    final norm = raw.replaceAll('#', '').replaceAll(RegExp(r'^PCM-', caseSensitive: false), '').trim().toLowerCase();
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    return {
      if (norm.isNotEmpty) norm,
      if (digits.isNotEmpty) digits,
      if (digits.isNotEmpty) 'pcm-$digits',
      if (digits.isNotEmpty) '# pcm-$digits',
      raw.trim().toLowerCase(),
    };
  }

  void invalidateDeletedUnit(String unitOrId, {String? phone, String? altId}) {
    final keys = _buildKeys(unitOrId);
    if (phone != null && phone.trim().isNotEmpty) keys.addAll(_buildKeys(phone));
    if (altId != null && altId.trim().isNotEmpty) keys.addAll(_buildKeys(altId));

    _deletedUnits.addAll(keys);

    _latestClients = _latestClients.where((c) {
      final cKeys = _buildKeys(c.unitNumber)..addAll(_buildKeys(c.id))..addAll(_buildKeys(c.phoneNumber));
      return !cKeys.any((k) => _deletedUnits.contains(k));
    }).toList();

    if (!_controller.isClosed && _controller.hasListener) {
      _controller.add(_latestClients);
    }
    SiteFolderMergeHelper.saveCachedClients(_latestClients);
  }

  void restoreDeletedUnit(String unitOrId) {
    final keys = _buildKeys(unitOrId);
    _deletedUnits.removeAll(keys);
    refreshFromCloud(force: true);
  }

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
          deleted.addAll(_buildKeys(u));
          deleted.addAll(_buildKeys(doc.id));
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
      final qKeys = _buildKeys(q.unitNumber)..addAll(_buildKeys(q.id?.toString() ?? ''));
      return !qKeys.any((k) => deleted.contains(k));
    }).toList();
    SiteFolderMergeHelper.mergeLocalQuotations(merged, activeLocal);

    final list = merged.values.where((c) {
      final cKeys = _buildKeys(c.unitNumber)..addAll(_buildKeys(c.id))..addAll(_buildKeys(c.phoneNumber));
      return !cKeys.any((k) => deleted.contains(k));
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
