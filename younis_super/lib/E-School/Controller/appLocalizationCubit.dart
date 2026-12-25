import 'package:fuodz/E-School/data/repositories/settingsRepository.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class AppLocalizationController extends GetxController {
  final SettingsRepository _settingsRepository;
  var currentLocale = Locale('en').obs;

  AppLocalizationController(this._settingsRepository);

  get currentLanguageCode => null;

  @override
  void onInit() {
    super.onInit();
    currentLocale.value = UiUtils.getLocaleFromLanguageCode(
      _settingsRepository.getCurrentLanguageCode(),
    );
  }

  void changeLanguage(String languageCode) {
    _settingsRepository.setCurrentLanguageCode(languageCode);
    currentLocale.value = UiUtils.getLocaleFromLanguageCode(languageCode);
  }
}
