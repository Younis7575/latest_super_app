import 'dart:async';
import 'package:cool_alert/cool_alert.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/services/app.service.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:velocity_x/velocity_x.dart';

import '../constants/app_colors.dart';

class AlertService {
  static Future<bool> showConfirm({
    String? title,
    String? text,
    String cancelBtnText = "Cancel",
    String confirmBtnText = "Ok",
    Function? onConfirm,
  }) async {
    bool result = false;

    await CoolAlert.show(
      context: AppService().navigatorKey.currentContext!,
      type: CoolAlertType.confirm,
      title: title,
      text: text,
      cancelBtnText: cancelBtnText.tr(),
      confirmBtnText: confirmBtnText.tr(),
      onConfirmBtnTap: () {
        if (onConfirm == null) {
          result = true;
          AppService().navigatorKey.currentContext?.pop();
        } else {
          onConfirm();
        }
      },
      backgroundColor:
          Theme.of(AppService().navigatorKey.currentContext!).cardColor,
      confirmBtnColor:
          Theme.of(AppService().navigatorKey.currentContext!).primaryColor,
      borderRadius: 0.0,
      confirmBtnTextStyle: TextStyle(
          color: AppColor
              .shimmerBaseColor), // Set text color to blue for the button
      cancelBtnTextStyle: TextStyle(
          color:
              AppColor.primaryColor), // Set text color to blue for the button
    );

    return result;
  }

  static Future<bool> success({
    String? title,
    String? text,
    String cancelBtnText = "Cancel",
    String confirmBtnText = "Ok",
  }) async {
    bool result = false;

    await CoolAlert.show(
      context: AppService().navigatorKey.currentContext!,
      type: CoolAlertType.success,
      title: title,
      text: text,
      cancelBtnText: cancelBtnText.tr(),
      confirmBtnText: confirmBtnText.tr(),
      onConfirmBtnTap: () {
        result = true;
        AppService().navigatorKey.currentContext?.pop();
      },

      backgroundColor:
          Theme.of(AppService().navigatorKey.currentContext!).cardColor,
      confirmBtnColor:
          Theme.of(AppService().navigatorKey.currentContext!).cardColor,
      borderRadius: 0.0, // Remove radius from the box
      confirmBtnTextStyle: TextStyle(
          color:
              Theme.of(AppService().navigatorKey.currentContext!).primaryColor),
    );

    return result;
  }

  static Future<bool> error({
    String? title,
    String? text,
    String confirmBtnText = "Ok",
  }) async {
    bool result = false;

    await CoolAlert.show(
      context: AppService().navigatorKey.currentContext!,
      type: CoolAlertType.error,
      title: title,
      text: text,
      confirmBtnText: confirmBtnText.tr(),
      onConfirmBtnTap: () {
        result = true;
        AppService().navigatorKey.currentContext?.pop();
      },
      backgroundColor:
          Theme.of(AppService().navigatorKey.currentContext!).cardColor,
      confirmBtnColor:
          AppColor.primaryColor, // Set confirm button color to blue
      borderRadius: 0.0, // Remove radius from the box
      confirmBtnTextStyle: TextStyle(
          color: Colors.blue), // Set text color to blue for the button
    );

    return result;
  }

  static Future<bool> warning({
    String? title,
    String? text,
    String confirmBtnText = "Ok",
  }) async {
    bool result = false;

    await CoolAlert.show(
      context: AppService().navigatorKey.currentContext!,
      type: CoolAlertType.warning,
      title: title,
      text: text,
      confirmBtnText: confirmBtnText.tr(),
      onConfirmBtnTap: () {
        result = true;
        AppService().navigatorKey.currentContext?.pop();
      },
      backgroundColor:
          Theme.of(AppService().navigatorKey.currentContext!).cardColor,
      confirmBtnColor:
          AppColor.primaryColor, // Set confirm button color to blue
      borderRadius: 0.0, // Remove radius from the box
      confirmBtnTextStyle: TextStyle(
          color:
              AppColor.primaryColor), // Set text color to blue for the button
    );

    return result;
  }

  static void showLoading() {
    CoolAlert.show(
      borderRadius: 0.0,
      context: AppService().navigatorKey.currentContext!,
      type: CoolAlertType.loading,
      title: "".tr(),
      text: "Processing. Please wait...".tr(),
      barrierDismissible: false,
    );
  }

  static void stopLoading() {
    AppService().navigatorKey.currentContext?.pop();
  }
}
