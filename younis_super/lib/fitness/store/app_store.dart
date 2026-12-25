// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/fitness/main.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fitness/extensions/system_utils.dart';
// import 'package:fuodz/fitness/language/app_localizations.dart';
// import 'package:fuodz/fitness/models/language_data_model.dart';
// import 'package:fuodz/fitness/extensions/colors.dart';
// import 'package:fuodz/fitness/extensions/constants.dart';
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'package:fuodz/fitness/extensions/shared_pref.dart';
// import 'package:fuodz/fitness/utils/app_constants.dart';
// import 'package:fuodz/fitness/language/base_language.dart';

// class AppStore extends GetxController {
//   // Observables
//   var isDarkMode = false.obs;
//   var isLoading = false.obs;
//   var selectedLanguageCode = ''.obs;
//   var signUpIndex = 0.obs;
//   var isSurvey = false.obs;
//   var adsType = ''.obs;
//   var bannerId = ''.obs;
//   var bannerIdIos = ''.obs;
//   var interstitialId = ''.obs;
//   var interstitialIdIos = ''.obs;

//   // Actions
//   void setLoading(bool val) => isLoading.value = val;

//   Future<void> setSurveyStatus() async {
//     // isSurvey.value = getBoolAsync(IS_FREE_TRIAL_START);
//   }

//   Future<void> setAdsType(String val) async {
//     adsType.value = val;
//   }

//   Future<void> setBannerId(String val) async {
//     bannerId.value = val;
//   }

//   Future<void> setBannerIdIos(String val) async {
//     bannerIdIos.value = val;
//   }

//   Future<void> setInterstitialId(String val) async {
//     interstitialId.value = val;
//   }

//   Future<void> setInterstitialIdIos(String val) async {
//     interstitialIdIos.value = val;
//   }

//   Future<void> setLanguage(String aCode, {BuildContext? context}) async {
//     // selectedLanguageDataModel = getSelectedLanguageModel(defaultLanguage: aCode);
//     selectedLanguageCode.value = getSelectedLanguageModel(defaultLanguage: defaultValues.defaultLanguage)!.languageCode!;

//     if (context != null) {
//       // languages = BaseLanguage.of(context)!;
//     }
//     // languages = await AppLocalizations().load(Locale(selectedLanguageCode.value));
//   }

//   Future<void> setDarkMode(bool aIsDarkMode) async {
//     isDarkMode.value = aIsDarkMode;

//     if (isDarkMode.value) {
//       textPrimaryColorGlobal = Colors.white;
//       textSecondaryColorGlobal = viewLineColor;
//       defaultLoaderBgColorGlobal = Colors.black26;
//       defaultLoaderprimaryColorGlobal = Colors.white;
//       appButtonBackgroundColorGlobal = Colors.white;
//       shadowColorGlobal = Colors.white12;
//       setStatusBarColor(scaffoldColorDark, statusBarBrightness: Brightness.light, statusBarIconBrightness: Brightness.light);
//     } else {
//       textPrimaryColorGlobal = textPrimaryColor;
//       textSecondaryColorGlobal = textSecondaryColor;
//       defaultLoaderBgColorGlobal = Colors.white;
//       defaultLoaderprimaryColorGlobal = primaryColor;
//       appButtonBackgroundColorGlobal = primaryColor;
//       shadowColorGlobal = Colors.black12;
//       setStatusBarColor(whiteColor, statusBarBrightness: Brightness.dark, statusBarIconBrightness: Brightness.dark);
//     }
//   }
// }


import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/language/app_localizations.dart';
import 'package:fuodz/fitness/models/language_data_model.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/extensions/shared_pref.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';
import 'package:fuodz/fitness/language/base_language.dart';

class AppStore extends GetxController {
  // Observables
  RxBool isDarkMode = false.obs;
  RxBool isLoading = false.obs;
  RxString selectedLanguageCode = ''.obs;
  RxInt signUpIndex = 0.obs;
  RxBool isSurvey = false.obs;
  RxString adsType = ''.obs;
  RxString bannerId = ''.obs;
  RxString bannerIdIos = ''.obs;
  RxString interstitialId = ''.obs;
  RxString interstitialIdIos = ''.obs;

  // Actions
  void setLoading(bool val) => isLoading.value = val;

  Future<void> setSurveyStatus() async {
    // Uncomment and adjust as needed
    // isSurvey.value = getBoolAsync(IS_FREE_TRIAL_START);
  }

  Future<void> setAdsType(String val) async {
    adsType.value = val;
  }

  Future<void> setBannerId(String val) async {
    bannerId.value = val;
  }

  Future<void> setBannerIdIos(String val) async {
    bannerIdIos.value = val;
  }

  Future<void> setInterstitialId(String val) async {
    interstitialId.value = val;
  }

  Future<void> setInterstitialIdIos(String val) async {
    interstitialIdIos.value = val;
  }

  Future<void> setLanguage(String aCode, {BuildContext? context}) async {
    // Update the selected language based on the given code
    selectedLanguageCode.value = getSelectedLanguageModel(defaultLanguage: defaultValues.defaultLanguage)!.languageCode!;

    if (context != null) {
      // Load the language based on the current context (if provided)
      // languages = BaseLanguage.of(context)!;
    }

    // Alternatively, load localization directly:
    // languages = await AppLocalizations().load(Locale(selectedLanguageCode.value));
  }

  Future<void> setDarkMode(bool aIsDarkMode) async {
    isDarkMode.value = aIsDarkMode;

    // Adjust UI settings based on dark mode status
    if (isDarkMode.value) {
      textPrimaryColorGlobal = Colors.white;
      textSecondaryColorGlobal = viewLineColor;
      defaultLoaderBgColorGlobal = Colors.black26;
      defaultLoaderprimaryColorGlobal = Colors.white;
      appButtonBackgroundColorGlobal = Colors.white;
      shadowColorGlobal = Colors.white12;
      setStatusBarColor(scaffoldColorDark, statusBarBrightness: Brightness.light, statusBarIconBrightness: Brightness.light);
    } else {
      textPrimaryColorGlobal = textPrimaryColor;
      textSecondaryColorGlobal = textSecondaryColor;
      defaultLoaderBgColorGlobal = Colors.white;
      defaultLoaderprimaryColorGlobal = primaryColor;
      appButtonBackgroundColorGlobal = primaryColor;
      shadowColorGlobal = Colors.black12;
      setStatusBarColor(whiteColor, statusBarBrightness: Brightness.dark, statusBarIconBrightness: Brightness.dark);
    }
  }
}
