import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'dart:convert';
import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:fuodz/consulting/widgets/lawyer_bottom_navigationt.dart';
import 'package:cool_alert/cool_alert.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_routes.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/constants/app_theme.dart';
import 'package:fuodz/client/requests/settings.request.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/services/firebase.service.dart';
import 'package:fuodz/utils/utils.dart';
import 'package:fuodz/widgets/cards/language_selector.view.dart';
import 'package:fuodz/zocdoc/views/Doctor/DoctorTabScreen.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'base.view_model.dart';

class SplashViewModel extends MyBaseViewModel {
  SplashViewModel(BuildContext context) {
    this.viewContext = context;
  }

  //
  SettingsRequest settingsRequest = SettingsRequest();

  //
  initialise() async {
    super.initialise();
    await loadAppSettings();
    if (AuthServices.authenticated()) {
      await AuthServices.getCurrentUser(force: true);
    }
  }

  //

  //
  loadAppSettings() async {
    setBusy(true);
    try {
      final appSettingsObject = await settingsRequest.appSettings();
      //app settings
      await updateAppVariables(appSettingsObject.body["strings"]);
      //colors
      await updateAppTheme(appSettingsObject.body["colors"]);
      loadNextPage();
    } catch (error) {
      setError(error);
      print("Error loading app settings ==> $error");
      //show a dialog
      CoolAlert.show(
        borderRadius: 0.0,
        context: viewContext,
        barrierDismissible: false,
        type: CoolAlertType.error,
        title: "An error occurred".tr(),
        text: "$error",
        confirmBtnText: "Retry".tr(),
        onConfirmBtnTap: () {
          Navigator.pop(viewContext);
          initialise();
        },
      );
    }
    setBusy(false);
  }

  //
  updateAppVariables(dynamic json) async {
    //
    await AppStrings.saveAppSettingsToLocalStorage(jsonEncode(json));
  }

  //theme change
  updateAppTheme(dynamic colorJson) async {
    //
    await AppColor.saveColorsToLocalStorage(jsonEncode(colorJson));

    AdaptiveTheme.of(viewContext).setTheme(
      light: AppTheme().lightTheme(),
      dark: AppTheme().darkTheme(),
      notify: true,
    );
    await AdaptiveTheme.of(viewContext).persist();
  }

  //
  loadNextPage() async {
    //
    await Utils.setJiffyLocale();
    //
    if (AuthServices.firstTimeOnApp()) {
      //choose language
      await showModalBottomSheet(
        context: viewContext,
        backgroundColor: PaintColor.bgColor,
        builder: (context) {
          return AppLanguageSelector();
        },
      );
    }
    //
    if (AuthServices.firstTimeOnApp()) {
      Navigator.of(viewContext).pushNamedAndRemoveUntil(
        AppRoutes.welcomeRoute,
        (Route<dynamic> route) => false,
      );
    } else {
      if (AuthServices.authenticated()) {
        final user = (await AuthServices.getCurrentUser(force: false));
        if (user.type == 'doctor') {
          Navigator.pushReplacement(viewContext,
              MaterialPageRoute(builder: (context) => DoctorTabsScreen()));
        } else if (user.type == 'lawyer') {
          Navigator.pushAndRemoveUntil(
            viewContext,
            MaterialPageRoute(
                builder: (context) => LawyerBottomNavigationWidget()),
            (_) => false,
          );
        } else {
          Navigator.of(viewContext).pushNamedAndRemoveUntil(
            user.role == 'driver'
                ? DriverAppRoutes.homeRoute
                : user.vendor_id == 0
                    ? AppRoutes.homeRoute
                    : VendorAppRoutes.homeRoute,
            (Route<dynamic> route) => false,
          );
        }
      } else {
        Navigator.of(viewContext).pushNamedAndRemoveUntil(
          AppRoutes.homeRoute,
          (Route<dynamic> route) => false,
        );
      }
    }

    //
    RemoteMessage? initialMessage =
        await FirebaseService().firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      //
      FirebaseService().saveNewNotification(initialMessage);
      FirebaseService().notificationPayloadData = initialMessage.data;
      FirebaseService().selectNotification("");
    }
  }
}
