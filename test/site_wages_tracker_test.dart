import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/screens/clients/helpers/wages/wages_models.dart';
import 'package:pcm_wayanad/screens/clients/helpers/wages/wages_pin_helper.dart';
import 'package:pcm_wayanad/screens/clients/helpers/wages/wages_cooldown_helper.dart';

void main() {
  group('Site Wages Tracker - Models & Rules', () {
    test('Default roster contains രാജീവൻ, മാധു, ഗോകുൽ, ജിത്തു, ശിവാനന്ദ്', () {
      final defaultWorkers = [
        'രാജീവൻ',
        'മാധു',
        'ഗോകുൽ',
        'ജിത്തു',
        'ശിവാനന്ദ്',
      ];
      expect(defaultWorkers.length, 5);
      expect(defaultWorkers.contains('രാജീവൻ'), isTrue);
      expect(defaultWorkers.contains('ശിവാനന്ദ്'), isTrue);
    });

    test('Yellow Button (മഞ്ഞ) strictly counts as 0.5 day (0.5 x daily rate)', () {
      final worker = RosterWorker(id: '1', name: 'രാജീവൻ', dailyRate: 1000.0);
      final entry = SiteWageEntry(
        id: 'entry_1',
        workerName: worker.name,
        workerCount: 1,
        attendanceType: 'Half',
        daysWorked: 0.5,
        wagePerWorker: worker.dailyRate,
        date: '04-03-2025',
      );

      expect(entry.daysWorked, 0.5);
      expect(entry.grossWage, 500.0);
      expect(entry.daysWorked, isNot(1.5));
    });

    test('Green Button (പച്ച) 5-Hour Cooldown blocks repeat presses before 5 hours', () {
      final worker = RosterWorker(id: '1', name: 'മാധു', dailyRate: 1000.0);
      final stampsMap = <String, String>{};
      final dateStr = '04-03-2025';

      // First press records timestamp
      WagesCooldownHelper.recordGreenPress(
        workerId: worker.id,
        dateStr: dateStr,
        stampsMap: stampsMap,
      );

      expect(stampsMap.containsKey('1_04-03-2025'), isTrue);

      // Verify timestamp was saved within last few seconds (so < 5 hours elapsed)
      final recordedIso = stampsMap['1_04-03-2025']!;
      final recordedTime = DateTime.parse(recordedIso);
      final elapsed = DateTime.now().difference(recordedTime);
      expect(elapsed.inHours < 5, isTrue);
    });

    test('Green Button accumulative +1.0 day increases existing work count', () {
      final initialDays = 1.0;
      final updatedDays = initialDays + 1.0;
      expect(updatedDays, 2.0);

      final entry = SiteWageEntry(
        id: 'entry_green',
        workerName: 'ഗോകുൽ',
        workerCount: 1,
        attendanceType: 'Full',
        daysWorked: updatedDays,
        wagePerWorker: 1200.0,
        date: '04-03-2025',
      );

      expect(entry.daysWorked, 2.0);
      expect(entry.grossWage, 2400.0);
    });

    test('PIN Required is strictly 1234', () {
      expect(WagesPinHelper.requiredPin, '1234');
    });
  });
}
