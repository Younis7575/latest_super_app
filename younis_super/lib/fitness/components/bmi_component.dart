import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/fitness_controller/bmi_controller.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';

import '../extensions/colors.dart';




class BMIComponent extends StatelessWidget {
  static String tag = '/BMIComponent';
  final BMIController bmiController = Get.put(BMIController()); // Instantiate the controller

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: 8),
      padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: boxDecorationWithRoundedCorners(
        borderRadius: radius(16),
        // backgroundColor: Get.isDarkMode ? context.cardColor : context.cardColor,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                decoration: boxDecorationWithRoundedCorners(
                  borderRadius: radius(8),
                  backgroundColor: Get.isDarkMode ? Colors.black : Colors.white,
                ),
                padding: EdgeInsets.all(6),
                child: Image.asset(
                  'assets/ic_calories.png', // Use your actual asset path
                  width: 22,
                  height: 22,
                  color: primaryColor,
                ),
              ),
              Text(
                'BMI', // Replace with your localization code
                style: boldTextStyle(size: 18, color: Get.isDarkMode ? primaryColor : black),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
          SizedBox(height: 12),
          Obx(() { // Reactive widget
            return Stack(
              children: [
                Positioned(
                  top: 32,
                  left: 25,
                  right: 25,
                  child: Column(
                    children: [
                      Text(
                        bmiController.mBMI.value.toStringAsFixed(2),
                        style: boldTextStyle(size: 22, height: 0),
                      ),
                      Text(
                        'Kcal', // Replace with your localization code
                        style: secondaryTextStyle(),
                      ),
                    ],
                  ).center(),
                ),
                SizedBox(
                  height: 100,
                  width: 100,
                  child: CircularProgressIndicator(
                    strokeWidth: 6,
                    backgroundColor: Colors.grey,
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                    value: bmiController.mBMI.value <= 0 ? 0.0 : bmiController.mBMI.value,
                  ),
                ).center(),
              ],
            );
          }),
          SizedBox(height: 8),
        ],
      ),
    );
  }
}
