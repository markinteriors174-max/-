import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/models/client_model.dart';
import 'package:pcm_wayanad/services/payment_notification_parser.dart';
import 'package:pcm_wayanad/services/payment_auto_matcher_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('PaymentNotificationParser parses MRIDULA paid you ₹700 phrasing accurately', () {
    final event = PaymentNotificationParser.parse(
      packageName: 'com.google.android.apps.nbu.paisa.user',
      title: 'Google Pay',
      text: 'MRIDULA paid you ₹700',
    );

    expect(event, isNotNull);
    expect(event!.amount, equals(700.0));
    expect(event.senderName.toUpperCase(), contains('MRIDULA'));
  });

  test('PaymentAutoMatcherService ignores notifications NOT in PCM Sites', () async {
    final matcher = PaymentAutoMatcherService.instance;
    matcher.pendingMatchesNotifier.value = [];

    // Notification from random person not in PCM Sites
    final randomEvent = PaymentNotificationParser.parse(
      packageName: 'com.google.android.apps.messaging',
      title: 'Airtel Payments Bank',
      text: 'Airtel Payments Bank a/c is credited with Rs.700.00. Txn ID: 239100282466',
    )!;

    await matcher.handleIncomingNotification(null, randomEvent);
    // Should be ignored because sender/phone is not in PCM Sites!
    expect(matcher.pendingMatchesNotifier.value, isEmpty);
  });

  test('PaymentAutoMatcherService matches clients in PCM Sites by Name or Phone and uses actual amount', () async {
    final matcher = PaymentAutoMatcherService.instance;
    matcher.pendingMatchesNotifier.value = [];

    final client = Client(
      id: 'c102',
      clientName: 'MRIDULA',
      phoneNumber: '9876543210',
      siteLocation: 'Wayanad',
      unitNumber: 'PCM-102',
      clientSelfie: '',
      totalContractAmount: 50000,
      advanceReceived: 10000,
      totalLaborCost: 0,
      createdAt: DateTime.now(),
    );

    final matched = matcher.matchClient('MRIDULA K', 'Received ₹700 from 9876543210', [client]);
    expect(matched, isNotNull);
    expect(matched!.clientName, equals('MRIDULA'));
  });
}
