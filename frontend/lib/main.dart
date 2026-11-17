import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider_package;
import 'app/app.dart';
import 'core/constants/backend_config.dart';
import 'core/constants/firebase_options.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/onboarding/providers/onboarding_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackendConfig.load();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    provider_package.MultiProvider(
      providers: [
        provider_package.ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        provider_package.ChangeNotifierProvider(
          create: (_) => OnboardingProvider(),
        ),
      ],
      child: const ProviderScope(
        child: TomatoDocApp(),
      ),
    ),
  );
}
