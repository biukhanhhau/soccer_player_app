import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Quản lý việc load và truy cập các chuỗi đã được dịch theo ngôn ngữ.
///
/// Class này load file JSON từ `assets/translations/` tương ứng với
/// ngôn ngữ hiện tại, rồi cung cấp method [translate] để lấy chuỗi đã dịch.
///
/// Cách dùng trong widget:
/// ```dart
/// final loc = AppLocalizations.of(context);
/// Text(loc.translate('appTitle'));
/// ```
class AppLocalizations {
  /// Locale hiện tại của app
  final Locale locale;

  /// Tạo instance với locale chỉ định
  AppLocalizations(this.locale);

  /// Lấy instance [AppLocalizations] từ BuildContext hiện tại.
  ///
  /// Gọi trong widget build để lấy object dịch thuật.
  /// Sẽ throw exception nếu [AppLocalizations.delegate] chưa được đăng ký.
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  /// Delegate cần đăng ký vào [MaterialApp.localizationsDelegates].
  ///
  /// Flutter dùng delegate này để biết khi nào load lại bản dịch.
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// Map lưu tất cả chuỗi đã dịch, key là tên chuỗi, value là bản dịch
  Map<String, String> _localizedStrings = {};

  /// Load file JSON dịch thuật từ assets theo locale hiện tại.
  ///
  /// Gọi bởi [_AppLocalizationsDelegate.load] khi app khởi động
  /// hoặc khi ngôn ngữ thay đổi.
  /// Trả về `true` khi load thành công.
  Future<bool> load() async {
    final jsonString = await rootBundle
        .loadString('assets/translations/${locale.languageCode}.json');
    final jsonMap = json.decode(jsonString) as Map<String, dynamic>;

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    return true;
  }

  /// Lấy chuỗi đã dịch theo [key].
  ///
  /// Nếu [key] không tồn tại trong file JSON, trả về chính [key] đó
  /// để dễ debug khi quên thêm translation.
  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }
}

/// Delegate để Flutter biết cách tạo và reload [AppLocalizations].
///
/// Class này implement [LocalizationsDelegate] theo đúng pattern
/// của Flutter localization.
class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  /// Constructor constant để tối ưu performance
  const _AppLocalizationsDelegate();

  /// App này chỉ hỗ trợ tiếng Anh ('en') và tiếng Pháp ('fr').
  ///
  /// [locale] là ngôn ngữ cần kiểm tra có hỗ trợ không.
  @override
  bool isSupported(Locale locale) {
    return ['en', 'fr'].contains(locale.languageCode);
  }

  /// Load và trả về instance [AppLocalizations] cho [locale] chỉ định.
  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  /// Không cần reload vì nội dung file JSON không thay đổi khi app đang chạy.
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
