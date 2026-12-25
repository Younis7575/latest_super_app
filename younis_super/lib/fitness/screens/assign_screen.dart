import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/fitness_controller/AssignController.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/screens/view_workouts_screen.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'view_all_diet.dart';
import 'package:get/get.dart';

class AssignScreen extends StatelessWidget {
  static String tag = '/AssignScreen';

  // Initialize the controller
  final AssignController controller = Get.put(AssignController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget(
        "'Assigned Workout & Diet'",
        context: context,
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(45),
          child: Container(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: context.dividerColor))),
            child: Row(
              children: [
                // Workouts tab
                Obx(() => Container(
                  padding: EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(width: 1.5, color: controller.isWorkoutSelected.value ? primaryColor : Colors.transparent)),
                  ),
                  child: Text(
                     "Workouts",
                    style: boldTextStyle(color: controller.isWorkoutSelected.value ? primaryColor : textSecondaryColorGlobal),
                  ).center(),
                ).onTap(() {
                  controller.toggleSelection(); // Toggle the selected tab
                }).expand()),

                // Diet tab
                Obx(() => Container(
                  padding: EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(width: 1.5, color: controller.isWorkoutSelected.value ? Colors.transparent : primaryColor)),
                  ),
                  child: Text(
                     "Diet",
                    style: boldTextStyle(color: controller.isWorkoutSelected.value ? textSecondaryColorGlobal : primaryColor),
                  ).center(),
                ).onTap(() {
                  controller.toggleSelection(); // Toggle the selected tab
                }).expand()),
              ],
            ).paddingSymmetric(horizontal: 16),
          ),
        ),
      ),
      // Reactive body content based on tab selection
      body: Obx(() => controller.isWorkoutSelected.value
          ? ViewWorkoutsScreen(isAssign: true)
          : ViewAllDiet(isAssign: true)),
    );
  }
}
