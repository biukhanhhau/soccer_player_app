import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'pages/home_page.dart';

/// Điểm khởi chạy của app
void main() {
  runApp(const MyApp());
}

/// Root widget của toàn bộ app.
///
/// Dùng StatefulWidget để có thể thay đổi ngôn ngữ khi user chọn
/// mà không cần rebuild lại từ đầu.
class MyApp extends StatefulWidget {
  /// Tạo MyApp widget
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

/// State của [MyApp], quản lý ngôn ngữ hiện tại của app
class _MyAppState extends State<MyApp> {
  /// Ngôn ngữ hiện tại, mặc định là tiếng Anh
  Locale _locale = const Locale('en');

  /// Đổi ngôn ngữ cho toàn bộ app.
  ///
  /// Được gọi từ [HomePage] khi user chọn ngôn ngữ khác từ menu.
  /// [newLocale] là ngôn ngữ mới muốn chuyển sang.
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
