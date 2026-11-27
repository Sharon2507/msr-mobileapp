import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_assets.dart';
import 'core/theme/app_theme.dart';
import 'screens/role_selection/role_selection_screen.dart';
import 'providers/language_provider.dart';

class MsrNewsApp extends StatelessWidget {
  const MsrNewsApp({super.key});
  @override
  Widget build(BuildContext context) {
    final languageCode = context.watch<LanguageProvider>().languageCode;
    return MaterialApp(
    title: 'MSR News Channel',
    debugShowCheckedModeBanner: false,
    locale: Locale(languageCode),
    supportedLocales: LanguageProvider.languages.keys
        .map((code) => Locale(code))
        .toList(growable: false),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: AppTheme.light,
    home: const RoleSelectionScreen(),
    builder: (context, child) => DecoratedBox(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppAssets.newsroomBackground),
          fit: BoxFit.cover,
          opacity: 0.22,
        ),
      ),
      child: child ?? const SizedBox.shrink(),
    ),
    );
  }
}
