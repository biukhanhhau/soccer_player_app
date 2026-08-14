import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const MyApp());
}

/// Root widget của app
/// Phải dùng StatefulWidget để có thể đổi ngôn ngữ khi user chọn
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Ngôn ngữ mặc định là English
  Locale _locale = const Locale('en');

  /// Đổi ngôn ngữ của toàn bộ app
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

      // Cài đặt localization theo Week 10
      locale: _locale,
      supportedLocales: const [
        Locale('en'), // English
        Locale('fr'), // French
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
