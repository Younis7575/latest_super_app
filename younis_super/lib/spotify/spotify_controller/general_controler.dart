

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../model/generalsettingmodel.dart';
import '../model/loginregistermodel.dart';
import '../model/pagesmodel.dart';
import '../model/successmodel.dart';
import '../utils/adhelper.dart';
import '../utils/sharedpre.dart';
import '../webservice/apiservices.dart';

class GeneralController extends GetxController {
  var generalSettingModel = GeneralSettingModel().obs;
  var pagesModel = PagesModel().obs;
  var loginSocialModel = LoginRegisterModel().obs;
  var loginOTPModel = LoginRegisterModel().obs;
  var loginTVModel = LoginRegisterModel().obs;
  var logoutModel = SuccessModel().obs;

  var loading = false.obs;
  String? appDescription;
  SharedPre sharedPre = SharedPre();

  Future<void> getGeneralSetting(BuildContext context) async {
    loading.value = true;

    generalSettingModel.value = await ApiService().genaralSetting();
    debugPrint(
        'generalSettingData status ==> ${generalSettingModel.value.status}');

    if (generalSettingModel.value.status == 200) {
      if (generalSettingModel.value.result != null) {
        for (var i = 0;
            i < (generalSettingModel.value.result?.length ?? 0);
            i++) {
          await sharedPre.save(
            generalSettingModel.value.result?[i].key.toString() ?? "",
            generalSettingModel.value.result?[i].value.toString() ?? "",
          );
          debugPrint(
              '${generalSettingModel.value.result?[i].key.toString()} ==> ${generalSettingModel.value.result?[i].value.toString()}');
        }

        appDescription = await sharedPre.read("app_desripation") ?? "";
        debugPrint("appDescription ===========> $appDescription");

        /* Get Ads Init */
        if (context.mounted && !kIsWeb) {
          AdHelper.getAds(context);
        }
      }
    }
    loading.value = false;
  }

  Future<void> getPages() async {
    loading.value = true;
    pagesModel.value = await ApiService().getPages();
    debugPrint("getPages status :==> ${pagesModel.value.status}");
    loading.value = false;
  }

  Future<void> getSignOut() async {
    loading.value = true;
    logoutModel.value = await ApiService().logout();
    debugPrint("getLogoutModel status :==> ${logoutModel.value.status}");
    loading.value = false;
  }

  Future<void> loginWithSocial(String email, String name, String type,
      String deviceType, File? profileImg) async {
    debugPrint("loginWithSocial email :==> $email");
    debugPrint("loginWithSocial name :==> $name");
    debugPrint("loginWithSocial type :==> $type");
    debugPrint("loginWithSocial profileImg :==> ${profileImg?.path}");

    loading.value = true;
    loginSocialModel.value = await ApiService().loginWithSocial(
      email,
      name,
      type,
      deviceType,
      profileImg,
    );
    debugPrint("loginWithSocial status :==> ${loginSocialModel.value.status}");
    debugPrint(
        "loginWithSocial message :==> ${loginSocialModel.value.message}");
    loading.value = false;
  }

  Future<void> loginWithOTP(String mobile) async {
    debugPrint("getLoginOTP mobile :==> $mobile");

    loading.value = true;
    loginOTPModel.value = await ApiService().loginWithOTP(mobile);
    debugPrint("login status :==> ${loginOTPModel.value.status}");
    debugPrint("login message :==> ${loginOTPModel.value.message}");
    loading.value = false;
  }
}
