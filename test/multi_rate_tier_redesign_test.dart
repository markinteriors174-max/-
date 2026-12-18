import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/screens/calculator/calculator_controller.dart';
import 'package:pcm_wayanad/models/rate_tier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('toggleTierSelection flips tier selection instantly for PDF inclusion', () {
    final ctrl = CalculatorController();
    ctrl.rateTiers = [
      RateTier(name: 'BASE', rate: 70, channel: 'Gyproc Ultra', board: 'Saint-Gobain', isSelected: true),
      RateTier(name: 'Premium', rate: 110, channel: 'Gyproc Ultra', board: 'Saint-Gobain', isSelected: true),
      RateTier(name: 'Luxury', rate: 180, channel: 'Gyproc Ultra', board: 'Saint-Gobain', isSelected: true),
    ];
    ctrl.selectedTierIds = ['BASE', 'Premium', 'Luxury'];

    // Toggle Premium OFF instantly
    ctrl.toggleTierSelection('Premium');
    expect(ctrl.rateTiers.firstWhere((t) => t.name == 'Premium').isSelected, isFalse);
    expect(ctrl.selectedTierIds.contains('Premium'), isFalse);

    // Toggle Premium ON instantly
    ctrl.toggleTierSelection('Premium');
    expect(ctrl.rateTiers.firstWhere((t) => t.name == 'Premium').isSelected, isTrue);
    expect(ctrl.selectedTierIds.contains('Premium'), isTrue);
  });
}
