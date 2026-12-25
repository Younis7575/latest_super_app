import 'package:fuodz/fitness/components/permission.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:get/get.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/shared_pref.dart';
import 'package:fuodz/fitness/models/bottom_bar_item_model.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:fuodz/fitness/extensions/LiveStream.dart';

class DashboardController extends GetxController {
  var currentIndex = 0.obs;

  // final List<BottomBarItemModel> bottomItemList = [
  //   BottomBarItemModel(iconData: ic_home_outline, selectedIconData: ic_home_fill,),
  //   BottomBarItemModel(iconData: ic_diet_outline, selectedIconData: ic_diet_fill,  ),
  //   BottomBarItemModel(iconData: ic_store_outline, selectedIconData: ic_store_fill,  ),
  //   BottomBarItemModel(iconData: ic_report_outline, selectedIconData: ic_report_fill,  ),
  //   // BottomBarItemModel(iconData: ic_user, selectedIconData: ic_user_fill_icon, labelText: languages.lblProfile),
  // ];
    final List<BottomBarItemModel> bottomItemList = [
    BottomBarItemModel(
      iconData: ic_home_outline,
      selectedIconData: ic_home_fill,
      labelText: "Home",  
    ),
    BottomBarItemModel(
      iconData: ic_diet_outline,
      selectedIconData: ic_diet_fill,
      labelText: "Diet",  
    ),
    BottomBarItemModel(
      iconData: ic_store_outline,
      selectedIconData: ic_store_fill,
      labelText: "Store", 
    ),
    BottomBarItemModel(
      iconData: ic_report_outline,
      selectedIconData: ic_report_fill,
      labelText: "Reports", 
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    init();

    // Listen for language changes
    LiveStream().on("LANGUAGE", (s) {
      update(); // Rebuild UI when language changes
    });
  }

  init() async {
    // Check theme mode
    // if (getIntAsync(THEME_MODE_INDEX) == ThemeModeSystem) {
    //   appStore.setDarkMode(MediaQuery.of(Get.context!).platformBrightness == Brightness.dark);
    // }

    // Fetch settings 
    Permissions.activityPermissionsGranted().catchError((e) {
      print("Fitness permissions: $e");
      return false;
    });
  }

  // Future<void> getSettingList() async {
  //   await getSettingApi().then((value) {
  //     // userStore.setCurrencyCodeID(value.currencySetting!.symbol!.validate());
  //     // userStore.setCurrencyPositionID(value.currencySetting!.position.validate());
  //     // userStore.setCurrencyCode(value.currencySetting!.code.validate());

  //     for (var item in value.data!) {
  //       switch (item.key) {
  //         case "terms_condition":
  //           // userStore.setTermsCondition(item.value.validate());
  //           // Get.to(()=>setTermsCondition(item.value.validate());
  //           break;
  //         case "privacy_policy":
  //           // userStore.setPrivacyPolicy(item.value.validate());
  //           break;
  //         case "ONESIGNAL_APP_ID":
  //           // userStore.setOneSignalAppID(item.value.validate());
  //           break;
  //         case "ONESIGNAL_REST_API_KEY":
  //           // userStore.setOnesignalRestApiKey(item.value.validate());
  //           break;
  //         case "ADMOB_BannerId":
  //           // userStore.setAdmobBannerId(item.value.validate());
  //           break;
  //         case "ADMOB_InterstitialId":
  //           // userStore.setAdmobInterstitialId(item.value.validate());
  //           break;
  //         case "ADMOB_BannerIdIos":
  //           // userStore.setAdmobBannerIdIos(item.value.validate());
  //           break;
  //         case "ADMOB_InterstitialIdIos":
  //           // userStore.setAdmobInterstitialIdIos(item.value.validate());
  //           break;
  //         case "CHATGPT_API_KEY":
  //           // userStore.setChatGptApiKey(item.value.validate());
  //           break;
  //       }
  //     }

  //     getSettingData();
  //   });
  // }

  void changeTab(int index) {
    currentIndex.value = index;
  }
}
