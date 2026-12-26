import 'dart:io';

import 'package:cool_alert/cool_alert.dart';
import 'package:custom_faqs/custom_faqs.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/vendor/pages/profile/account_delete.page.dart';
import 'package:fuodz/vendor/pages/splash.page.dart';
import 'package:fuodz/constants/vendor_api.dart';
import 'package:fuodz/constants/app_routes.dart';
import 'package:fuodz/constants/app_strings.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/vendor/requests/auth.request.dart';
import 'package:fuodz/services/auth.service.dart';
import 'package:fuodz/vendor/view_models/base.view_model.dart';
import 'package:fuodz/vendor/widgets/cards/language_selector.view.dart';
import 'package:localize_and_translate/localize_and_translate.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:velocity_x/velocity_x.dart';

class ProfileViewModel extends MyBaseViewModel {
  //
  String appVersionInfo = "";
  User? currentUser;

  //
  AuthRequest _authRequest = AuthRequest();

  ProfileViewModel(BuildContext context) {
    this.viewContext = context;
  }

  void initialise() async {
    //
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    String versionName = packageInfo.version;
    String versionCode = packageInfo.buildNumber;
    appVersionInfo = "$versionName($versionCode)";
    setBusy(true);
    currentUser = await AuthServices.getCurrentUser(force: true);
    setBusy(false);
  }

  /**
   * Edit Profile
   */

  openEditProfile() async {
    final result = await Navigator.of(viewContext).pushNamed(
      VendorAppRoutes.editProfileRoute,
    );

    if (result != null && result is bool && result) {
      initialise();
    }
  }

  /**
   * Change Password
   */

  openChangePassword() async {
    Navigator.of(viewContext).pushNamed(
      VendorAppRoutes.changePasswordRoute,
    );
  }

  /**
   * Logout
   */
  logoutPressed() async {
    CoolAlert.show(
       backgroundColor: PaintColor.PaintBlue ,
      borderRadius: 0.0,
      context: viewContext,
      type: CoolAlertType.confirm,
      title: "Logout".tr(),
      text: "Are you sure you want to logout?".tr(),
      onConfirmBtnTap: () {
        viewContext.pop();
        processLogout();
      },
      confirmBtnColor: PaintColor.PaintNeon
    );
  }

  void processLogout() async {
    //
    CoolAlert.show(
      borderRadius: 0.0,
      context: viewContext,
      type: CoolAlertType.loading,
      title: "Logout".tr(),
      text: "Logging out Please wait...".tr(),
      barrierDismissible: false,
    );

    //
    final apiResponse = await _authRequest.logoutRequest();

    //
    viewContext.pop();

    if (!apiResponse.allGood) {
      //
      CoolAlert.show(
        borderRadius: 0.0,
        context: viewContext,
        type: CoolAlertType.error,
        title: "Logout",
        text: apiResponse.message,
      );
    } else {
      //
      await AuthServices.logout();
      Navigator.of(viewContext).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => SplashPage()),
        (route) => false,
      );
    }
  }

  openNotification() async {
    Navigator.of(viewContext).pushNamed(
      VendorAppRoutes.notificationsRoute,
    );
  }

  /**
   * App Rating & Review
   */
  openReviewApp() async {
    final InAppReview inAppReview = InAppReview.instance;
    if (Platform.isAndroid) {
      inAppReview.openStoreListing(appStoreId: AppStrings.appStoreId);
    } else if (await inAppReview.isAvailable()) {
      inAppReview.requestReview();
    } else {
      inAppReview.openStoreListing(appStoreId: AppStrings.appStoreId);
    }
  }

  openFaqs() {
    viewContext.nextPage(
      CustomFaqPage(
        title: 'Faqs'.tr(),
        link: VendorApi.baseUrl + VendorApi.faqs,
        appBarColor: PaintColor.appBarColor,
        appBarTitleColor: Colors.white,
        backgroundColor: PaintColor.bgColor,
        textColor: Colors.white,
      ),
    );
  }

  //
  openPrivacyPolicy() async {
    final url = VendorApi.privacyPolicy;
    openWebpageLink(url);
  }

  openTerms() {
    final url = VendorApi.terms;
    openWebpageLink(url);
  }

  //
  openContactUs() async {
    final url = VendorApi.contactUs;
    openWebpageLink(url);
  }

  openLivesupport() async {
    final url = VendorApi.inappSupport;
    openWebpageLink(url);
  }

  //
  changeLanguage() async {
    showModalBottomSheet(
      backgroundColor: Theme.of(viewContext).colorScheme.background,
      context: viewContext,
      isScrollControlled: true,
      builder: (context) {
        return AppLanguageSelector();
      },
    );
  }

  deleteAccount() {
    viewContext.nextPage(AccountDeletePage());
  }
}
