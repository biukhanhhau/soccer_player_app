import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Handles loading and accessing translated strings based on the current language.
///
/// This class loads a JSON file from 'assets/translations/' that matches the
/// current locale, then provides [translate] to look up any string by key.
///
/// Usage in a widget:
/// ```dart
/// final loc = AppLocalizations.of(context);
/// Text(loc.translate('appTitle'));
/// ```
class AppLocalizations {
  /// The current locale of the app
  final Locale locale;

  /// Creates an instance for the given locale
  AppLocalizations(this.locale);

  /// Gets the [AppLocalizations] instance from the current BuildContext.
  ///
  /// Call this inside a widget's build method to get the translation object.
  /// Throws if [AppLocalizations.delegate] hasn't been registered in MaterialApp.
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  /// The delegate that needs to be added to [MaterialApp.localizationsDelegates].
  ///
  /// Flutter uses this to know when to reload translations.
  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// Stores all translated strings - key is the string name, value is the translation
  Map<String, String> _localizedStrings = {};

  /// Loads the JSON translation file for the current locale from assets.
  ///
  /// Called by [_AppLocalizationsDelegate.load] when the app starts or
  /// when the language changes. Returns true when done.
  Future<bool> load() async {
    final jsonString = await rootBundle
        .loadString('assets/translations/${locale.languageCode}.json');
    final jsonMap = json.decode(jsonString) as Map<String, dynamic>;

    _localizedStrings = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });

    return true;
  }

  /// Looks up a translated string by [key].
  ///
  /// If the key doesn't exist in the JSON file, it just returns the key itself
  /// so it's easy to spot missing translations during development.
  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }
}

/// Delegate that tells Flutter how to create and reload [AppLocalizations].
///
/// Implements [LocalizationsDelegate] following the standard Flutter i18n pattern.
class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  /// Constant constructor for performance
  const _AppLocalizationsDelegate();

  /// Only English and French are supported right now.
  @override
  bool isSupported(Locale locale) {
    return ['en', 'fr'].contains(locale.languageCode);
  }

  /// Creates and loads [AppLocalizations] for the given [locale].
  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  /// No need to reload since the JSON files don't change while the app is running.
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
