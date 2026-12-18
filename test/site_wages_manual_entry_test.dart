import 'package:flutter_test/flutter_test.dart';
import 'package:pcm_wayanad/screens/clients/helpers/wages/wages_date_header.dart';
import 'package:pcm_wayanad/screens/clients/helpers/wages/wages_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('SiteWageEntry calculates manual wage and net payable accurately', () {
    final entry = SiteWageEntry(
      id: 'w1_18-12-2026',
      workerName: 'മാധു',
      workerCount: 1,
      wagePerWorker: 1200.0,
      advanceAmount: 200.0,
      date: '18-12-2026',
    );

    expect(entry.grossWage, equals(1200.0));
    expect(entry.netPayable, equals(1000.0));
  });

  test('Cumulative site wages totals calculate Total Earned, Paid, and Balance Due', () {
    final entries = [
      SiteWageEntry(id: '1', workerName: 'മാധു', workerCount: 1, wagePerWorker: 1200, advanceAmount: 1200, date: '17-12-2026'),
      SiteWageEntry(id: '2', workerName: 'ഗോകുൽ', workerCount: 1, wagePerWorker: 1000, advanceAmount: 500, date: '18-12-2026'),
      SiteWageEntry(id: '3', workerName: 'ജിത്തു', workerCount: 1, wagePerWorker: 800, advanceAmount: 0, date: '18-12-2026'),
    ];

    final double totalEarned = entries.fold(0.0, (s, e) => s + e.grossWage);
    final double totalPaid = entries.fold(0.0, (s, e) => s + e.advanceAmount);
    final double balanceDue = totalEarned - totalPaid;

    expect(totalEarned, equals(3000.0));
    expect(totalPaid, equals(1700.0));
    expect(balanceDue, equals(1300.0));
  });

  test('WagesDateHeader formats Malayalam weekday string', () {
    final date = DateTime(2026, 12, 18);
    final weekdayStr = WagesDateHeader.getWeekdayMalayalam(date);
    expect(weekdayStr, contains('Friday / വെള്ളി'));
  });
}
