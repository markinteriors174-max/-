import 'package:flutter/material.dart';
import 'wages_models.dart';

class WagesCooldownHelper {
  static const Duration cooldownDuration = Duration(hours: 5);

  static bool canPressGreen({
    required BuildContext context,
    required RosterWorker worker,
    required String dateStr,
    required Map<String, String> stampsMap,
  }) {
    final stampKey = '${worker.id}_$dateStr';
    final lastIso = stampsMap[stampKey];

    if (lastIso != null && lastIso.isNotEmpty) {
      try {
        final lastTime = DateTime.parse(lastIso);
        final elapsed = DateTime.now().difference(lastTime);

        if (elapsed < cooldownDuration) {
          final remaining = cooldownDuration - elapsed;
          final hours = remaining.inHours;
          final mins = remaining.inMinutes.remainder(60);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('⏱️ 5-Hour Cooldown Active for ${worker.name}! Please wait ${hours}h ${mins}m before adding next full day.'),
              backgroundColor: const Color(0xFFD97706),
              duration: const Duration(seconds: 4),
            ),
          );
          return false;
        }
      } catch (_) {}
    }
    return true;
  }

  static void recordGreenPress({
    required String workerId,
    required String dateStr,
    required Map<String, String> stampsMap,
  }) {
    final stampKey = '${workerId}_$dateStr';
    stampsMap[stampKey] = DateTime.now().toIso8601String();
  }
}
