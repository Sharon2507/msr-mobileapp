import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/language_provider.dart';
import 'providers/news_provider.dart';
import 'providers/nav_provider.dart';
import 'providers/registration_provider.dart';
import 'providers/location_provider.dart';
import 'providers/reports_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        // Replace the default mock repository when the news API is ready.
        ChangeNotifierProvider(create: (_) => NewsProvider()..refresh()),
        ChangeNotifierProvider(create: (_) => NavProvider()),
        ChangeNotifierProvider(create: (_) => RegistrationProvider()),
        ChangeNotifierProvider(create: (_) => ReportsProvider()..refresh()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
      ],
      child: const MsrNewsApp(),
    ),
  );
}
