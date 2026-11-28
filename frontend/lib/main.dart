import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'app/app.dart';
import 'app/theme/theme_provider.dart';
import 'core/constants/backend_config.dart';
import 'core/constants/firebase_options.dart';
import 'core/localization/app_language.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/history/providers/history_provider.dart';
import 'features/onboarding/providers/onboarding_provider.dart';
import 'features/plants/providers/plants_provider.dart';
import 'features/scan/providers/scan_provider.dart';
import 'features/weather/providers/weather_provider.dart';
import 'services/ai_service.dart';
import 'services/backend_warmup_service.dart';
import 'services/plant_storage_service.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    tz.initializeTimeZones();
  } catch (_) {}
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
          create: (_) => ScanNotifier(
            AIService(),
            warmupService: BackendWarmupService.instance,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => HistoryNotifier(StorageService()),
        ),
        ChangeNotifierProvider(
          create: (_) => PlantsNotifier(PlantStorageService()),
        ),
        ChangeNotifierProvider(
          create: (_) => WeatherNotifier(),
        ),
      ],
      child: const TomatoDocApp(),
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    BackendWarmupService.instance.warmUp();
  });
}
