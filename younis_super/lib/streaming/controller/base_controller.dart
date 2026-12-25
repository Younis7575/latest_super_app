
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class BaseController extends GetxController {
  static var share = BaseController();
  bool isLoading = false;

  void startLoading() {
    CustomUI.loader();
    isLoading = true;
    update();
  }

  void stopLoading() {
    if (isLoading) {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      isLoading = false;
      update();
    }
  }

  void showSnackBar(String? title) {
    if (Get.isSnackbarOpen) {
      return;
    }

    Get.rawSnackbar(
      messageText: Text(
        title ?? '',
        style: const TextStyle(
            fontFamily: FontRes.regular, fontSize: 15, color: ColorRes.white),
      ),
      snackPosition: SnackPosition.BOTTOM,
      borderRadius: 8,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      backgroundColor: Theme.of(Get.context!).cardTheme.color ?? ColorRes.white,
      forwardAnimationCurve: Curves.fastLinearToSlowEaseIn,
      backgroundGradient: const LinearGradient(
        colors: [
          ColorRes.bamboo,
          ColorRes.pastelOrange,
        ],
      ),
    );
  }

  void setPortraitMode() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    // manual status bar and bottom bar
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
    update();
  }

  void setLandscapeMode() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
    ]);
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [],
    );
    update();
  }
}
