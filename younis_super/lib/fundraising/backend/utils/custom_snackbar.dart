import 'package:fuodz/fundraising/utils/custom_color.dart';
import 'package:fuodz/fundraising/utils/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomSnackBar {
  static success(String message) {
    return Get.snackbar('Success', message,
        margin: EdgeInsets.all(Dimensions.marginSize * 0.5),
        backgroundColor: CustomColor.blackColor,
        colorText: CustomColor.whiteColor,
        leftBarIndicatorColor: CustomColor.greenColor,
        progressIndicatorBackgroundColor: Colors.red,
        isDismissible: true,
        animationDuration: Duration(seconds: 1),
        snackPosition: SnackPosition.BOTTOM,
        borderRadius: 5.0,
        mainButton: TextButton(
            onPressed: () {
              Get.back();
            },
            child: Text("Dismiss")),
        // boxShadows: BoxShadow()
        icon: Icon(
          Icons.check_circle_rounded,
          color: CustomColor.greenColor,
        ));
  }

  static error(String message) {
    return Get.snackbar('Alert', message,
        margin: EdgeInsets.all(Dimensions.marginSize * 0.5),
        backgroundColor: CustomColor.blackColor,
        colorText: CustomColor.whiteColor,
        leftBarIndicatorColor: CustomColor.redColor,
        progressIndicatorBackgroundColor: CustomColor.redColor,
        isDismissible: true,
        animationDuration: Duration(seconds: 1),
        snackPosition: SnackPosition.BOTTOM,
        borderRadius: 5.0,
        mainButton: TextButton(
            onPressed: () {
              Get.back();
            },
            child: Text("Dismiss")),
        // boxShadows: BoxShadow()
        icon: Icon(
          Icons.warning,
          color: CustomColor.redColor,
        ));
  }
}
