import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Lớp này xử lý việc load và truy cập các chuỗi đã dịch
/// Mỗi khi app đổi ngôn ngữ, nó sẽ load lại file json tương ứng
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  /// Lấy instance AppLocalizations từ context hiện tại
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  /// Delegate cần thiết để đăng ký với MaterialApp
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // Map chứa tất cả các chuỗi đã load từ file json
  Map<String, String> _localizedStrings = {};

  /// Load file json dịch thuật theo ngôn ngữ hiện tại
  Future<bool> load() async {
    final jsonString = await rootBundle
        .loadString('assets/translations/${locale.languageCode}.json');
    final jsonMap = json.decode(jsonString) as Map<String, dynamic>;

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    return true;
  }

  /// Dịch một key sang ngôn ngữ hiện tại
  /// Nếu không tìm thấy key thì trả về chính cái key đó
  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }
}

/// Delegate này giúp Flutter biết khi nào cần load lại bản dịch
class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  /// Chỉ hỗ trợ English và French thôi
  @override
  bool isSupported(Locale locale) {
    return ['en', 'fr'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
