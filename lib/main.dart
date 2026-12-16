import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/language_provider.dart';
import 'providers/navigation_provider.dart';
import 'screens/auth/email_login_screen.dart';
import 'screens/clients/client_profile_portal_screen.dart';
import 'screens/clients/web_client_portal_screen.dart';
import 'screens/main_navigation.dart';
import 'services/auth_service.dart';
import 'services/client_service.dart';
import 'services/fcm_admin_notification_service.dart';
import 'services/firebase_boot_helper.dart';
import 'services/safe_preferences.dart';
import 'services/web_chime_audio.dart';
import 'theme/app_theme.dart';

Future<void> _migrateUiPrefs() async {
  final prefs = await SafePreferences.getInstance().timeout(const Duration(seconds: 3), onTimeout: () => SafePreferences.getInstance());
  if (prefs == null) return;
  final u = prefs.getString('ui_unitNumber');
  if (u != null && (u.toUpperCase().contains('UNIT') || !u.startsWith('# PCM-'))) {
    await prefs.setString('ui_unitNumber', ClientService.normalizeUnitNumber(u));
  }
  final loc = prefs.getString('ui_location');
  if (loc != null && (loc.toLowerCase().contains('thrissur') || loc.contains(RegExp(r'\(\s*-?\d+')))) {
    await prefs.setString('ui_location', 'Arichalil Tea Shop, Eranjanikunnu');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  try {
    await FirebaseBootHelper.initializeCoreAndFirestore();
    if (!kIsWeb && Firebase.apps.isNotEmpty) FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (e) {
    if (kDebugMode) debugPrint('PCM App: Firebase Init Notice: $e');
  }
  try {
    final prefs = await SafePreferences.getInstance();
    final isDarkMode = prefs?.getBool('isDarkMode') ?? false;
    await _migrateUiPrefs();
    await AuthService.instance.init();
    runApp(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider.value(value: AuthService.instance),
      ],
      child: PCMApp(isDarkMode: isDarkMode),
    ));
  } catch (e) {
    runApp(MaterialApp(home: Scaffold(body: Center(child: Text('PCM Portal Initialization Error. Please refresh.\n$e', textAlign: TextAlign.center)))));
  }
}

class PCMApp extends StatelessWidget {
  final bool isDarkMode;
  const PCMApp({super.key, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PCM Admin & Client Hub',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => Listener(onPointerDown: (_) => WebChimeAudio.unlock(), behavior: HitTestBehavior.translucent, child: child ?? const SizedBox.shrink()),
      home: kIsWeb ? const WebClientPortalScreen() : const RoleNavigationShell(),
      onGenerateRoute: (settings) {
        final name = (settings.name ?? '').toLowerCase();
        if (name.contains('/worker')) return MaterialPageRoute(builder: (_) => const EmailLoginScreen());
        if (name.contains('/client')) return MaterialPageRoute(builder: (_) => const ClientProfilePortalScreen());
        if (name.contains('/portal') || name.contains('/project/')) return MaterialPageRoute(builder: (_) => const WebClientPortalScreen());
        return MaterialPageRoute(builder: (_) => kIsWeb ? const WebClientPortalScreen() : const RoleNavigationShell());
      },
      onUnknownRoute: (_) => MaterialPageRoute(builder: (_) => kIsWeb ? const WebClientPortalScreen() : const RoleNavigationShell()),
    );
  }
}
