import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/constants.dart';
import 'services/theme_service.dart';
import 'services/localization_service.dart';
import 'services/local_db_service.dart';
import 'viewmodels/settings_viewmodel.dart';
import 'viewmodels/home_viewmodel.dart';
import 'viewmodels/recipe_viewmodel.dart';
import 'views/splash_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env
  await dotenv.load(fileName: ".env");

  // Initialize Hive
  await Hive.initFlutter();
  await Hive.openBox(AppConstants.historyBoxName);
  await Hive.openBox(AppConstants.favoritesBoxName);

  // Load SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final languageCode =
      prefs.getString(AppConstants.languageCodePref) ?? AppConstants.defaultLanguage;
  final themeMode = _themeModeFromString(
      prefs.getString(AppConstants.themeModeKey) ?? 'system');
  final apiKey = prefs.getString(AppConstants.apiKeyPref) ?? '';

  final localDb = LocalDbService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LocalizationService(languageCode),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(prefs, languageCode, themeMode, apiKey),
        ),
        ChangeNotifierProvider(
          create: (_) => RecipeViewModel(localDb),
        ),
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(localDb),
        ),
      ],
      child: const GustoAIApp(),
    ),
  );
}

ThemeMode _themeModeFromString(String value) {
  switch (value) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

class GustoAIApp extends StatelessWidget {
  const GustoAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: settings.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SplashView(),
    );
  }
}
