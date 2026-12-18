import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/notification_debug_log_service.dart';
import '../../services/payment_auto_matcher_service.dart';
import '../../services/payment_notification_parser.dart';
import '../../services/site_folder_stream_service.dart';

class DebugNotificationLogDialog {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.80,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.bug_report, color: Color(0xFFD97706), size: 20),
                    SizedBox(width: 8),
                    Text('DEBUG NOTIFICATION LOG', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF0F172A))),
                  ],
                ),
                IconButton(icon: const Icon(Icons.close, size: 20), onPressed: () => Navigator.pop(ctx)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white),
                    icon: const Icon(Icons.play_arrow_rounded, size: 18),
                    label: const Text('TEST NOTIFICATION', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                    onPressed: () {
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
                    },
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => NotificationDebugLogService.instance.clear(),
                  child: const Text('CLEAR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ValueListenableBuilder<List<NotificationDebugLogItem>>(
                valueListenable: NotificationDebugLogService.instance.logsNotifier,
                builder: (context, logs, child) {
                  if (logs.isEmpty) {
                    return const Center(child: Text('No notification logs recorded yet.', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)));
                  }
                  return ListView.separated(
                    itemCount: logs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, idx) {
                      final log = logs[idx];
                      final timeStr = DateFormat('HH:mm:ss').format(log.timestamp);
                      final isMatched = log.status.startsWith('MATCHED');
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(log.text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                        subtitle: Text('$timeStr • ${log.packageName}', style: const TextStyle(fontSize: 9.5, color: Colors.grey)),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isMatched ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            log.status,
                            style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: isMatched ? const Color(0xFF15803D) : const Color(0xFF475569)),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
