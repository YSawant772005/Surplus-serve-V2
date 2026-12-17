import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Web-only Firebase options.
///
/// Android/iOS continue to use google-services.json / GoogleService-Info.plist.
/// On web, Firebase needs options passed explicitly. Placeholder values let the
/// UI boot for a local demo; replace them in .env with your real Firebase project.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    String value(String key, String fallback) {
      final loaded = dotenv.env[key]?.trim();
      return (loaded == null || loaded.isEmpty || loaded.startsWith('your_'))
          ? fallback
          : loaded;
    }

    return FirebaseOptions(
      apiKey: value('FIREBASE_WEB_API_KEY', 'demo-web-api-key'),
      appId: value(
        'FIREBASE_WEB_APP_ID',
        '1:000000000000:web:0000000000000000000000',
      ),
      messagingSenderId: value(
        'FIREBASE_WEB_MESSAGING_SENDER_ID',
        '000000000000',
      ),
      projectId: value('FIREBASE_WEB_PROJECT_ID', 'surplusserve-demo'),
      authDomain: value(
        'FIREBASE_WEB_AUTH_DOMAIN',
        'surplusserve-demo.firebaseapp.com',
      ),
      storageBucket: value(
        'FIREBASE_WEB_STORAGE_BUCKET',
        'surplusserve-demo.firebasestorage.app',
      ),
    );
  }
}
