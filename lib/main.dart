import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'pages/home_page.dart';

/// Entry point of the app
void main() {
  runApp(const MyApp());
}

/// Root widget of the app.
///
/// Using StatefulWidget here so we can switch the language at runtime
/// without needing to restart the whole app.
class MyApp extends StatefulWidget {
  /// Creates the MyApp widget
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

/// State for [MyApp], keeps track of the current locale
class _MyAppState extends State<MyApp> {
  /// Default language is English
  Locale _locale = const Locale('en');

  /// Called from [HomePage] when the user picks a different language from the menu.
  /// [newLocale] is the locale the user selected.
  void _changeLocale(Locale newLocale) {
    setState(() {
      _locale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Soccer Player Manager',
      debugShowCheckedModeBanner: false,

      // Localization setup - supports English and French
      locale: _locale,
      supportedLocales: const [
        Locale('en'),
        Locale('fr'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),

      home: HomePage(onLocaleChange: _changeLocale),
    );
  }
}
