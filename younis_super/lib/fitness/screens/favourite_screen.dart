import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/fitness_controller/favourite_controller.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/screens/view_workouts_screen.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'view_all_diet.dart';
import 'package:get/get.dart';

class FavouriteScreen extends StatelessWidget {
  static String tag = '/FavouriteScreen';

  final int index;
  final FavouriteController controller = Get.put(FavouriteController()); // Instantiate controller

  FavouriteScreen({required this.index});

  @override
  Widget build(BuildContext context) {
    // Set initial selection based on index
    if (index == 0) {
      controller.isWorkoutSelected.value = true;
    } else {
      controller.isWorkoutSelected.value = false;
    }

    return Scaffold(
      appBar: appBarWidget(
         "FavoriteWorkoutAndNutristions",
        context: context,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(45),
          child: Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.dividerColor))),
            child: Row(
              children: [
                Obx(() => // Use Obx for reactive updates
                Container(
                  padding: EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(width: 1.5, color: controller.isWorkoutSelected.value ? primaryColor : Colors.transparent)),
                  ),
                  child: Text(
                     "Workouts",
                    style: boldTextStyle(color: controller.isWorkoutSelected.value ? primaryColor : textSecondaryColorGlobal),
                  ).center(),
                ).onTap(() {
                  controller.isWorkoutSelected.value = true; // Set workout selected
                }).expand(),
                ),
                Obx(() =>
                    Container(
                      padding: EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(width: 1.5, color: controller.isWorkoutSelected.value ? Colors.transparent : primaryColor)),
                      ),
                      child: Text(
                         "Diet",
                        style: boldTextStyle(color: controller.isWorkoutSelected.value ? textSecondaryColorGlobal : primaryColor),
                      ).center(),
                    ).onTap(() {
                      controller.isWorkoutSelected.value = false; // Set diet selected
                    }).expand(),
                ),
              ],
            ).paddingSymmetric(horizontal: 16),
          ),
        ),
      ),
      body: Obx(() => // Use Obx to reactively update the body
      controller.isWorkoutSelected.value
          ? ViewWorkoutsScreen(isFav: true)
          : ViewAllDiet(isFav: true),
      ),
    );
  }
}
