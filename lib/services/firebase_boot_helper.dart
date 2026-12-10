import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FirebaseBootHelper {
  static bool _firestoreConfigured = false;

  static const FirebaseOptions webOptions = FirebaseOptions(
    apiKey: 'AIzaSyCBAxjvRnOSA6r4UPs2VK7P3lWd5beK1nQ',
    appId: '1:949356430964:web:2da1263f2f419f77763321',
    messagingSenderId: '949356430964',
    projectId: 'premier-ceiling-master-381b0',
    authDomain: 'premier-ceiling-master-381b0.firebaseapp.com',
    storageBucket: 'premier-ceiling-master-381b0.firebasestorage.app',
  );

  static Future<void> initializeCoreAndFirestore() async {
    if (Firebase.apps.isEmpty) {
      if (kIsWeb) {
        await Firebase.initializeApp(options: webOptions);
      } else {
        try {
          await Firebase.initializeApp();
        } catch (_) {
          await Firebase.initializeApp(options: webOptions);
        }
      }
    }

    if (_firestoreConfigured) return;
    _firestoreConfigured = true;

    // Set Firestore settings ONCE before any read/write or clearPersistence call.
    // Never call clearPersistence() at boot, as it initializes Firestore first and breaks Web Target IDs.
    try {
      FirebaseFirestore.instance.settings = kIsWeb
          ? const Settings(persistenceEnabled: false)
          : const Settings(
              persistenceEnabled: true,
              cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
            );
    } catch (e) {
      if (kDebugMode) debugPrint('PCM App: Firestore settings notice: $e');
    }

    if (!kIsWeb) {
      try {
        await FirebaseFirestore.instance.enableNetwork().catchError((e) {
          if (kDebugMode) debugPrint('PCM App: Firestore enableNetwork notice: $e');
        });
      } catch (_) {}
    }
  }
}
