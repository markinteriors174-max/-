import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/screens/clients/helpers/expenses/site_expense_item.dart';
import 'package:pcm_wayanad/screens/clients/helpers/rentals/rental_days_entry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SiteExpenseItem and RentalDaysEntry persist phone number and upiId cleanly', () {
    final exp = SiteExpenseItem(
      id: 'e1',
      description: 'Hardware Shop',
      amount: 1500,
      date: '18-12-2026',
      phoneNumber: '9876543210',
      upiId: 'hardware@okaxis',
    );

    expect(exp.phoneNumber, equals('9876543210'));
    expect(exp.upiId, equals('hardware@okaxis'));

    final expMap = exp.toMap();
    final restoredExp = SiteExpenseItem.fromMap(expMap);
    expect(restoredExp.phoneNumber, equals('9876543210'));
    expect(restoredExp.upiId, equals('hardware@okaxis'));

    final rental = RentalDaysEntry(
      id: 'r1',
      itemName: 'Scaffolding Supplier',
      dailyRate: 500,
      startDate: DateTime(2026, 12, 10),
      endDate: DateTime(2026, 12, 18),
      phoneNumber: '9123456789',
      upiId: 'scaffolding@upi',
    );

    expect(rental.phoneNumber, equals('9123456789'));
    expect(rental.upiId, equals('scaffolding@upi'));

    final rentalMap = rental.toMap();
    final restoredRental = RentalDaysEntry.fromMap(rentalMap);
    expect(restoredRental.phoneNumber, equals('9123456789'));
    expect(restoredRental.upiId, equals('scaffolding@upi'));
  });
}
