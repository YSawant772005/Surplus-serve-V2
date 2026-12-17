// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'constants/app_constants.dart';
import 'constants/app_theme.dart';
import 'demo/demo_data.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/demo/demo_home_page.dart';
import 'services/debug_fcm.dart';

// Services
import 'services/auth_service.dart';
import 'services/notification_service.dart';

// Screens
import 'screens/profile/profile_setup_page.dart';
import 'screens/dashboard/dashboard_page.dart';

/// Shared across the whole demo so donor and NGO views always tally.
final demoState = DemoState();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // .env is intentionally git-ignored. The app should still boot without it;
  // maps/payments simply need real keys to be added locally.
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    try {
      await dotenv.load(fileName: '.env.example');
    } catch (_) {
      // No env file at all — still boot so the demo doesn't hard-crash.
    }
    if (kDebugMode) debugPrint('⚠️ .env not found — using example defaults.');
  }

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } else {
    await Firebase.initializeApp();
  }

  // Never leak the FCM token in a release build.
  if (kDebugMode) {
    await debugGetAndPrintFcmToken();
  }

  final authService = AuthService();
  try {
    await NotificationService().initialize(authService);
  } catch (e, st) {
    if (kDebugMode) debugPrint('❌ NotificationService init error: $e\n$st');
  }

  runApp(const SurplusServeApp());
}

class SurplusServeApp extends StatelessWidget {
  const SurplusServeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routes: {
        '/': (context) => const AuthGate(),
        '/demo': (context) => DemoHomePage(state: demoState),
        '/home': (context) => const DashboardPage(),
        '/dashboard': (context) => const DashboardPage(),

        // Profile setup route
        '/profile_setup': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
          return ProfileSetupPage(
            userId: args['userId'] as String,
            role: args['role'] as String?,
          );
        },
      },
    );
  }
}