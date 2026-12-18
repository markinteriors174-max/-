import 'package:flutter/foundation.dart';

class NotificationDebugLogItem {
  final String title;
  final String text;
  final String packageName;
  final String status;
  final DateTime timestamp;

  NotificationDebugLogItem({
    required this.title,
    required this.text,
    required this.packageName,
    required this.status,
    required this.timestamp,
  });
}

class NotificationDebugLogService {
  static final NotificationDebugLogService instance = NotificationDebugLogService._init();
  final ValueNotifier<List<NotificationDebugLogItem>> logsNotifier = ValueNotifier([]);

  NotificationDebugLogService._init();

  void log({
    required String title,
    required String text,
    required String packageName,
    required String status,
  }) {
    final item = NotificationDebugLogItem(
      title: title,
      text: text,
      packageName: packageName,
      status: status,
      timestamp: DateTime.now(),
    );
    final current = List<NotificationDebugLogItem>.from(logsNotifier.value);
    current.insert(0, item);
    if (current.length > 50) current.removeLast();
    logsNotifier.value = current;
  }

  void clear() {
    logsNotifier.value = [];
  }
}
