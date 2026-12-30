import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:language_info_plus/src/model/language_model.dart';
import 'package:language_info_plus/src/resource/english_names.dart';
import 'package:language_info_plus/src/resource/supported_locales.dart';

abstract class LanguageInfoPlus {
  static final List<Language> _languages = [];
  static final Map<String, String> _localizedNames = {};

  static const Map<String, String> _legacyLanguageAliases = {
    'bh': 'bho',
    'in': 'id',
    'iw': 'he',
    'ji': 'yi',
    'jw': 'jv',
    'mo': 'ro',
    'sh': 'sr',
    'tl': 'fil',
  };

  static const Set<String> _latinAmericanSpanishRegions = {
    'AR',
    'BO',
    'BR',
    'BZ',
    'CL',
    'CO',
    'CR',
    'CU',
    'DO',
    'EC',
    'GT',
    'HN',
    'MX',
    'NI',
    'PA',
    'PE',
    'PR',
    'PY',
    'SV',
    'US',
    'UY',
    'VE',
  };

  static Locale get _deviceLocale =>
      WidgetsBinding.instance.platformDispatcher.locale;

  static bool get isLocalizationSupported => _localizedNames.isNotEmpty;

  static String _getAssetPath(String localeKey) {
    return 'packages/language_info_plus/assets/localized_names/$localeKey.json';
  }

  /// Resolves the most specific available CLDR asset key for [locale],
  /// handling script subtags (e.g. `zh_Hant`, `sr_Latn`) and regional variants.
  static String? resolveAssetLocale(Locale locale) {
    final rawLang = locale.languageCode.trim().toLowerCase();
    if (rawLang.isEmpty) return null;
    final lang =
        _legacyLanguageAliases[rawLang] ?? (rawLang == 'no' ? 'nb' : rawLang);

    String? script = locale.scriptCode?.trim();
    if (script != null && script.isNotEmpty) {
      script = script.length == 4
          ? '${script[0].toUpperCase()}${script.substring(1).toLowerCase()}'
          : script;
    } else {
      script = null;
    }

    String? country = locale.countryCode?.trim().toUpperCase();
    if (country != null && country.isEmpty) {
      country = null;
    }

    // Infer default Chinese script from region when scriptCode is omitted
    if (lang == 'zh' && script == null && country != null) {
      if (country == 'TW' || country == 'HK' || country == 'MO') {
        script = 'Hant';
      } else if (country == 'CN' || country == 'SG') {
        script = 'Hans';
      }
    }

    final candidates = <String>[
      if (script != null && country != null) '${lang}_${script}_$country',
      if (country != null) '${lang}_$country',
      if (script != null) '${lang}_$script',
      if (lang == 'es' &&
          country != null &&
          _latinAmericanSpanishRegions.contains(country))
        'es_419',
      if (lang == 'en' && country != null && country != 'US') 'en_001',
      lang,
      if (rawLang != lang) rawLang,
    ];

    for (final candidate in candidates) {
      if (supportedLocalizedLocales.contains(candidate)) {
        return candidate;
      }
    }
    return null;
  }

  /// Initializes localized names based on [locale] (or the device's locale).
  static Future<void> _initializeLocalizedName({Locale? locale}) async {
    final targetLocale = locale ?? _deviceLocale;
    final resolvedKey = resolveAssetLocale(targetLocale);
    _languages.clear();
    _localizedNames.clear();

    if (resolvedKey == null) {
      return;
    }

    try {
      final String assetPath = _getAssetPath(resolvedKey);
      final String jsonString = await rootBundle.loadString(assetPath);
      _localizedNames.addAll(
        Map<String, String>.from(json.decode(jsonString) as Map),
      );
    } catch (_) {}
  }

  /// Returns a list of all available languages.
  static List<Language> get languages {
    if (_languages.isEmpty) {
      englishNames.forEach((code, name) {
        _languages.add(
          Language.fromMap(
            {'code': code, 'name': name},
            localizedName: _localizedNames[code],
          ),
        );
      });
    }
    return _languages;
  }

  /// The current device locale derived from [WidgetsBinding.instance.platformDispatcher.locale].
  static Locale get deviceLocale => _deviceLocale;

  /// Matches the device's language code to a [Language].
  static Language get deviceLanguage {
    final languageCode = _deviceLocale.languageCode;
    return getLanguageByCode(languageCode) ??
        Language(code: languageCode, name: languageCode);
  }

  static String _normalizeLanguageCode(String rawCode) {
    final trimmed = rawCode.trim().replaceAll('_', '-');
    if (trimmed.isEmpty) return '';

    final parts = trimmed.split('-').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '';

    final base = parts.first.toLowerCase();
    if (parts.length == 1) {
      return _legacyLanguageAliases[base] ?? base;
    }

    final formattedSubtags = <String>[];
    for (final sub in parts.skip(1)) {
      if (sub.length == 4 && RegExp(r'^[a-zA-Z]{4}$').hasMatch(sub)) {
        formattedSubtags.add(
          '${sub[0].toUpperCase()}${sub.substring(1).toLowerCase()}',
        );
      } else if (sub.length == 2 || sub.length == 3) {
        formattedSubtags.add(sub.toUpperCase());
      } else {
        formattedSubtags.add(sub.toLowerCase());
      }
    }

    final normalizedBase = _legacyLanguageAliases[base] ?? base;
    return '$normalizedBase-${formattedSubtags.join('-')}';
  }

  /// Fetches a [Language] by its BCP 47 / ISO 639 code (e.g., `"en"`, `"ko"`, `"zh-Hant"`, `"zh-TW"`).
  ///
  /// Returns `null` if not found.
  static Language? getLanguageByCode(String languageCode) {
    String? resolvedCode =
        englishNames.containsKey(languageCode) ? languageCode : null;

    if (resolvedCode == null) {
      final normalized = _normalizeLanguageCode(languageCode);
      if (englishNames.containsKey(normalized)) {
        resolvedCode = normalized;
      }
    }

    if (resolvedCode == null) {
      return null;
    }

    return Language.fromMap(
      {
        'name': englishNames[resolvedCode]!,
        'code': resolvedCode,
      },
      localizedName: _localizedNames[resolvedCode],
    );
  }
}

/// Loads localized language names based on [locale] (defaults to the device's locale).
///
/// Must be called before accessing [Language.localizedName].
/// It is recommended to call this function in `main()` before running the app.
Future<void> initializeLanguage({Locale? locale}) async {
  await LanguageInfoPlus._initializeLocalizedName(locale: locale);
}
