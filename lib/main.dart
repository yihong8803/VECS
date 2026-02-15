import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vecs/core/routes/app_routes.dart';
import 'package:vecs/core/routes/navigation_service.dart';
import 'package:vecs/core/routes/route_generator.dart';
import 'package:vecs/core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final code = prefs.getString('selected_language') ?? 'en';
  final startLocale = code == 'ms' ? const Locale('ms') : const Locale('en');
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ms')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: startLocale,
      child: const VecsApp(),
    ),
  );
}

class VecsApp extends StatelessWidget {
  const VecsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VECS',
      debugShowCheckedModeBanner: false,
      navigatorKey: NavigationService().navigatorKey,
      theme: AppTheme.lightTheme,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: RouteGenerator.generateRoute,
    );
  }
}
