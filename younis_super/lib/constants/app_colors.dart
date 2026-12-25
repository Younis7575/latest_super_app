import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/services/app.service.dart';
import 'package:fuodz/services/local_storage.service.dart';
import 'package:velocity_x/velocity_x.dart';

class AppColor {
  static Color get accentColor => Color(0xFF0A0A0A);
  static Color get primaryColor => Colors.grey;
  static Color get primaryColorDark => Colors.grey;
  static Color get cursorColor => primaryColor;

  //material color
  static MaterialColor get accentMaterialColor => MaterialColor(
        0xFFfdbb26,
        <int, Color>{
          50: Color(0xFF0A0A0A),
          100: Color(0xFF0A0A0A),
          200: Color(0xFF0A0A0A),
          300: Color(0xFF0A0A0A),
          400: Color(0xFF0A0A0A),
          500: Color(0xFF0A0A0A),
          600: Color(0xFF0A0A0A),
          700: Color(0xFF0A0A0A),
          800: Color(0xFF0A0A0A),
          900: Color(0xFF0A0A0A),
        },
      );
  static MaterialColor get primaryMaterialColor => MaterialColor(
        0xFFfdbb26,
        <int, Color>{
          50: Color(0xFF0A0A0A),
          100: Color(0xFF0A0A0A),
          200: Color(0xFF0A0A0A),
          300: Color(0xFF0A0A0A),
          400: Color(0xFF0A0A0A),
          500: Color(0xFF0A0A0A),
          600: Color(0xFF0A0A0A),
          700: Color(0xFF0A0A0A),
          800: Color(0xFF0A0A0A),
          900: Color(0xFF0A0A0A),
        },
      );
  static Color get primaryMaterialColorDark =>
      Vx.hexToColor(colorEnv('primaryColorDark'));
  static Color get cursorMaterialColor => primaryColor;

  //onboarding colors
  static Color get onboarding1Color =>
      Vx.hexToColor(colorEnv('onboarding1Color'));
  static Color get onboarding2Color =>
      Vx.hexToColor(colorEnv('onboarding2Color'));
  static Color get onboarding3Color =>
      Vx.hexToColor(colorEnv('onboarding3Color'));

  static Color get onboardingIndicatorDotColor =>
      Vx.hexToColor(colorEnv('onboardingIndicatorDotColor'));
  static Color get onboardingIndicatorActiveDotColor =>
      Vx.hexToColor(colorEnv('onboardingIndicatorActiveDotColor'));
  static Color get deliveredColor => getStausColor("delivered");

  //Shimmer Colors
  static Color shimmerBaseColor = Colors.grey.shade300;
  static Color shimmerHighlightColor = Colors.grey.shade200;

  //inputs
  static Color get inputFillColor => Colors.grey[200]!;
  static Color get iconHintColor => Colors.grey[500]!;

  static Color get openColor => Vx.hexToColor(colorEnv('openColor'));
  static Color get closeColor => Vx.hexToColor(colorEnv('closeColor'));
  static Color get deliveryColor => Vx.hexToColor(colorEnv('deliveryColor'));
  static Color get pickupColor => Vx.hexToColor(colorEnv('pickupColor'));
  static Color get ratingColor => Vx.hexToColor(colorEnv('ratingColor'));

  static Color get faintBgColor {
    try {
      final isLightMode =
          AppService().navigatorKey.currentContext?.brightness ==
              Brightness.light;
      return isLightMode ? Vx.hexToColor("#1C1B20") : Vx.hexToColor("#1C1B20");
    } catch (error) {
      return Colors.white;
    }
  }

  static Color getStausColor(String status) {
    //'pending','preparing','enroute','failed','cancelled','delivered'
    final statusColorName = "${status}Color";
    try {
      return Vx.hexToColor(colorEnv(statusColorName));
    } catch (error) {
      return Vx.hexToColor(colorEnv('pendingColor'));
    }
  }

  //saving
  static Future<bool> saveColorsToLocalStorage(String colorsMap) async {
    return await LocalStorageService.prefs!
        .setString(AppStrings.appColors, colorsMap);
  }

  static dynamic appColorsObject;
  static Future<void> getColorsFromLocalStorage() async {
    appColorsObject =
        LocalStorageService.prefs!.getString(AppStrings.appColors);
    if (appColorsObject != null) {
      appColorsObject = jsonDecode(appColorsObject);
    }
  }

  static String colorEnv(String colorRef) {
    //
    getColorsFromLocalStorage();
    //
    String? selectedColor =
        appColorsObject != null ? appColorsObject[colorRef] : "#000000";
    if (selectedColor == null) {
      selectedColor = "#000000";
    }
    return selectedColor;
  }
}
