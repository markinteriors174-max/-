import 'package:flutter/material.dart';
import 'package:notification_listener_service/notification_listener_service.dart';
import '../../services/payment_auto_matcher_service.dart';
import '../../services/payment_notification_parser.dart';
import '../../services/site_folder_stream_service.dart';
import 'debug_notification_log_dialog.dart';

class NotificationAccessPermissionCard extends StatefulWidget {
  const NotificationAccessPermissionCard({super.key});

  @override
  State<NotificationAccessPermissionCard> createState() => _NotificationAccessPermissionCardState();
}

class _NotificationAccessPermissionCardState extends State<NotificationAccessPermissionCard> {
  bool _granted = false;

  @override
  void initState() {
    super.initState();
    _checkPermission();
  }

  Future<void> _checkPermission() async {
    try {
      final status = await NotificationListenerService.isPermissionGranted();
      if (mounted) setState(() => _granted = status);
    } catch (_) {}
  }

  Future<void> _requestPermission() async {
    try {
      await NotificationListenerService.requestPermission();
      await Future.delayed(const Duration(seconds: 1));
      await _checkPermission();
    } catch (_) {}
  }

  void _triggerTestNotification() {
    final activeClients = SiteFolderStreamService.instance.currentClients;
    final String targetName = activeClients.isNotEmpty ? activeClients.first.clientName : 'MRIDULA';
    final testEvent = PaymentNotificationParser.parse(
      packageName: 'com.google.android.apps.nbu.paisa.user',
      title: 'Google Pay',
      text: '$targetName paid you ₹700',
    );
    if (testEvent != null) {
      PaymentAutoMatcherService.instance.handleIncomingNotification(context, testEvent);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _granted ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _granted ? const Color(0xFF86EFAC) : const Color(0xFFFDE68A)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                _granted ? Icons.check_circle_rounded : Icons.notifications_active_outlined,
                color: _granted ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'GPay Payment Auto-Matcher',
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11.5, color: _granted ? const Color(0xFF166534) : const Color(0xFF92400E)),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: _granted ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(_granted ? 'ACTIVE' : 'OFF', style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900)),
                        ),
                      ],
                    ),
                    Text(
                      _granted ? 'Listening for credit alerts & auto-matching payments' : 'Grant Notification Access to auto-detect GPay/UPI payments',
                      style: const TextStyle(fontSize: 9.5, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              if (!_granted)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD97706), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                  onPressed: _requestPermission,
                  child: const Text('ENABLE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 4)),
                  icon: const Icon(Icons.play_circle_outline, size: 14),
                  label: const Text('TEST NOTIFICATION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  onPressed: _triggerTestNotification,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 4)),
                  icon: const Icon(Icons.bug_report_outlined, size: 14),
                  label: const Text('DEBUG LOGS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                  onPressed: () => DebugNotificationLogDialog.show(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
