import 'dart:convert';

import 'package:fuodz/E-School/utils/appLanguages.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
//

//For localization of app
class AppLocalization {
  final Locale locale;

  //it will hold key of text and it's values in given language
  late Map<String, String> _localizedValues;

  AppLocalization(this.locale);

  //to access applocalization instance any where in app using context
  static AppLocalization? of(BuildContext context) {
    return Localizations.of(context, AppLocalization);
  }

  //to load json(language) from assets
  Future loadJson() async {
    final String languageJsonName = locale.countryCode == null
        ? locale.languageCode
        : "${locale.languageCode}-${locale.countryCode}";
    Map<String, dynamic> mappedJson = {};
    try {
      //value from rootbundle will be encoded string
      mappedJson = json.decode(
        await rootBundle.loadString('assets/languages/$languageJsonName.json'),
      );
    } catch (e) {
      // The translation file is not bundled: getTranslatedValues() then shows
      // the key itself in readable form.
      debugPrint("E-School translations not loaded: $e");
    }

    _localizedValues =
        mappedJson.map((key, value) => MapEntry(key, value.toString()));
  }

  //to get translated value of given title/key
  String? getTranslatedValues(String? key) {
    if (_localizedValues.isEmpty && key!.isNotEmpty) {
      // "noticeBoard" -> "Notice Board"
      final words = key.replaceAllMapped(
        RegExp(r'(?<=[a-z])[A-Z]'),
        (match) => ' ${match[0]}',
      );
      return words[0].toUpperCase() + words.substring(1);
    }
    return _localizedValues[key!];
  }

  //need to declare custom delegate
  static const LocalizationsDelegate<AppLocalization> delegate =
      _AppLocalizationDelegate();
}

//Custom app delegate
class _AppLocalizationDelegate extends LocalizationsDelegate<AppLocalization> {
  const _AppLocalizationDelegate();

  //providing all supporated languages
  @override
  bool isSupported(Locale locale) {
    //
    return appLanguages
        .map(
          (appLanguage) =>
              UiUtils.getLocaleFromLanguageCode(appLanguage.languageCode),
        )
        .toList()
        .contains(locale);
  }

  //load languageCode.json files
  @override
  Future<AppLocalization> load(Locale locale) async {
    final AppLocalization localization = AppLocalization(locale);
    await localization.loadJson();
    return localization;
  }

  @override
  bool shouldReload(LocalizationsDelegate<AppLocalization> old) {
    return false;
  }
}
