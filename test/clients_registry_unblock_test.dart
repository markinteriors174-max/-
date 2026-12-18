import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pcm_wayanad/services/site_folder_stream_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('SiteFolderStreamService currentClients returns cached clients synchronously without hanging', () {
    final service = SiteFolderStreamService.instance;
    expect(service.currentClients, isNotNull);
  });
}
