## 2.0.0

- **BREAKING**: Synchronized all language codes and English/localized names with official **Unicode CLDR v49.1.0** (`cldr-localenames-full`), removing invalid/non-standard codes (`us`, `kz`, `ls`, `sx`, `ns`, `sb`, `div`, `en-CB`, `sr-SP`) and deprecated duplicate ISO 639-1 entries (`iw`, `in`, `ji`, `jw`, `mo`, `bh`, `sh`) from `LanguageInfoPlus.languages` (legacy codes still resolve to their canonical equivalents via `getLanguageByCode`).
- Synchronized all 316 BCP 47 language codes 1:1 across 363 distinct CLDR locale dictionaries (`assets/localized_names/*.json`), standardizing regional `<lang>-<CC>` display names (`Language (Country)`), fixing upstream CLDR typos, and restoring valid ISO 639-3 languages (`fil`, `ceb`, `ckb`, `haw`, `hmn`, etc.).
- Enhanced locale resolution to distinguish script and regional variants (such as `zh_Hant` / `zh_TW` / `zh_HK`, `sr_Latn`, `pt_PT`, `es_419`, `en_GB`) and added an optional `locale` parameter to `initializeLanguage({Locale? locale})`.
- Fixed a caching issue where `LanguageInfoPlus.languages` retained stale entries if accessed before `initializeLanguage()`.
- Updated example app iOS and Android build configurations (Gradle 9.5.0, AGP 9.3.1, Kotlin 2.4.20) for Flutter 3.50+ compatibility.

## 1.1.1

- Replace deprecated `package:flutter/material.dart` import with style-neutral `package:flutter/widgets.dart` for Flutter 3.50+ compatibility (and migrate example app to `package:material_ui`).

## 1.1.0

- Support additional languages (e.g., zh-MO, es-MX, etc.). You can filter out any languages you don’t need. 

## 1.0.1

- Add isLocalizationSupported

## 1.0.0

- Initial release