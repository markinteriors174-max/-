import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:notification_listener_service/notification_listener_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/client_model.dart';
import '../models/pending_payment_match.dart';
import 'notification_debug_log_service.dart';
import 'payment_notification_parser.dart';
import 'site_button_voice_guide.dart';
import 'site_folder_stream_service.dart';

class PaymentAutoMatcherService {
  static final PaymentAutoMatcherService instance = PaymentAutoMatcherService._init();
  static const String _storageKey = 'pcm_pending_payment_matches_v1';
  final ValueNotifier<List<PendingPaymentMatch>> pendingMatchesNotifier = ValueNotifier([]);
  bool _listening = false;

  PaymentAutoMatcherService._init() {
    loadPendingQueue();
  }

  void startListening(BuildContext context) {
    if (_listening) return;
    _listening = true;
    try {
      NotificationListenerService.notificationsStream.listen((event) {
        NotificationDebugLogService.instance.log(
          title: event.title, text: event.content, packageName: event.packageName, status: 'RAW OS EVENT RECEIVED',
        );
        final parsed = PaymentNotificationParser.parse(
          packageName: event.packageName, title: event.title, text: event.content,
        );
        if (parsed != null && context.mounted) {
          handleIncomingNotification(context, parsed);
        }
      }, onError: (err) => debugPrint('Notification listener stream error: $err'));
    } catch (e) {
      debugPrint('NotificationListenerService start notice: $e');
    }
  }

  Future<void> loadPendingQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> list = jsonDecode(raw);
        pendingMatchesNotifier.value = list.map((e) => PendingPaymentMatch.fromMap(Map<String, dynamic>.from(e))).where((m) => m.status == 'pending').toList();
      }
    } catch (_) {}
  }

  Future<void> _saveQueue(List<PendingPaymentMatch> list) async {
    try {
      pendingMatchesNotifier.value = list.where((m) => m.status == 'pending').toList();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(list.map((m) => m.toMap()).toList()));
    } catch (_) {}
  }

  Client? matchClient(String senderName, String rawText, List<Client> clients) {
    final sLower = senderName.trim().toLowerCase();
    final textLower = rawText.toLowerCase();
    final phoneMatches = RegExp(r'\b\d{10}\b').allMatches(rawText).map((m) => m.group(0)!).toSet();

    for (final c in clients) {
      if (c.isFinished) continue;

      final cPhone = c.phoneNumber.replaceAll(RegExp(r'\D'), '');
      if (cPhone.length >= 10) {
        final cPhone10 = cPhone.substring(cPhone.length - 10);
        if (phoneMatches.contains(cPhone10) || textLower.contains(cPhone10)) return c;
      }

      if (sLower.isNotEmpty && sLower != 'unknown bank credit') {
        final cLower = c.clientName.trim().toLowerCase();
        if (cLower.isEmpty) continue;
        if (cLower == sLower || cLower.contains(sLower) || sLower.contains(cLower)) return c;
        final sTokens = sLower.split(RegExp(r'\s+')).where((t) => t.length >= 2).toSet();
        final cTokens = cLower.split(RegExp(r'\s+')).where((t) => t.length >= 2).toSet();
        if (sTokens.isNotEmpty && cTokens.isNotEmpty && sTokens.intersection(cTokens).isNotEmpty) return c;
      }
    }
    return null;
  }

  Future<void> handleIncomingNotification(BuildContext? context, ParsedPaymentEvent event) async {
    final activeClients = SiteFolderStreamService.instance.currentClients;
    final matched = matchClient(event.senderName, event.rawText, activeClients);

    // STRICT MATCHING RULE: Only alert/queue IF matched to a client in PCM Sites!
    if (matched == null) {
      NotificationDebugLogService.instance.log(
        title: 'Payment Filter', text: event.rawText, packageName: event.packageName, status: 'Skipped: Not in PCM Sites',
      );
      return;
    }

    final currentQueue = List<PendingPaymentMatch>.from(pendingMatchesNotifier.value);
    final matchItem = PendingPaymentMatch(
      id: 'pay_${event.timestamp.millisecondsSinceEpoch}', amount: event.amount, senderName: event.senderName.isNotEmpty ? event.senderName : matched.clientName,
      matchedClientId: matched.id, matchedClientName: matched.clientName, matchedClientUnit: matched.unitNumber,
      matchedClientBalance: (matched.totalContractAmount - matched.advanceReceived).clamp(0.0, double.infinity),
      rawText: event.rawText, timestamp: event.timestamp, txnId: event.txnId, bankSource: event.bankSource,
    );

    final existingIdx = currentQueue.indexWhere((m) {
      final isSameAmount = (m.amount - event.amount).abs() < 0.01;
      final isSameClient = m.matchedClientId == matched.id || m.matchedClientUnit == matched.unitNumber;
      final isWithin2Mins = event.timestamp.difference(m.timestamp).inSeconds.abs() <= 120;
      return isSameAmount && isSameClient && isWithin2Mins;
    });

    if (existingIdx != -1) {
      currentQueue[existingIdx] = matchItem;
    } else {
      currentQueue.insert(0, matchItem);
    }

    await _saveQueue(currentQueue);

    if (context != null && context.mounted) {
      SiteButtonVoiceGuide.instance.speak(context, 'Payment', '${matched.clientName}, പൈസ, അയച്ചിട്ടുണ്ട്');
    }
  }

  Future<void> resolveMatch(String matchId, {required String newStatus}) async {
    final currentQueue = List<PendingPaymentMatch>.from(pendingMatchesNotifier.value);
    final updated = currentQueue.map((m) => m.id == matchId ? PendingPaymentMatch(id: m.id, amount: m.amount, senderName: m.senderName, matchedClientId: m.matchedClientId, matchedClientName: m.matchedClientName, matchedClientUnit: m.matchedClientUnit, matchedClientBalance: m.matchedClientBalance, rawText: m.rawText, timestamp: m.timestamp, status: newStatus, txnId: m.txnId, bankSource: m.bankSource) : m).toList();
    await _saveQueue(updated);
  }
}
