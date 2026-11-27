import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/app.dart';
import 'app/theme/theme_provider.dart';
import 'core/constants/backend_config.dart';
import 'core/constants/firebase_options.dart';
import 'core/localization/app_language.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/history/providers/history_provider.dart';
import 'features/onboarding/providers/onboarding_provider.dart';
import 'features/scan/providers/scan_provider.dart';
import 'services/ai_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackendConfig.load();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => OnboardingProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeModeNotifier(),
        ),
        ChangeNotifierProvider(
          create: (_) => LanguageNotifier(),
        ),
        ChangeNotifierProvider(
          create: (_) => ScanNotifier(AIService()),
        ),
        ChangeNotifierProvider(
          create: (_) => HistoryNotifier(StorageService()),
        ),
      ],
      child: const TomatoDocApp(),
    ),
  );
}
