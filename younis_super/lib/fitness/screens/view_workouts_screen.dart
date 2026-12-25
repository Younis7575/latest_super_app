import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

import 'package:fuodz/fitness/components/workout_component.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/fitness_controller/view_workouts_controller.dart';
import 'package:fuodz/fitness/screens/no_data_screen.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';

import 'package:get/get.dart';

class ViewWorkoutsScreen extends StatelessWidget {
  final bool? isFav;
  final bool? isAssign;

  ViewWorkoutsScreen({this.isFav = false, this.isAssign = false});

  @override
  Widget build(BuildContext context) {
    final ViewWorkoutsController controller = Get.put(ViewWorkoutsController(isFav: isFav, isAssign: isAssign)); // Initialize the controller

    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMoreWorkouts(); // Load more workouts when scrolled to the bottom
        // }
      });

    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: (isFav == true || isAssign == true)
          ? PreferredSize(preferredSize: Size.fromHeight(0), child: SizedBox())
          : appBarWidget( "Workouts", elevation: 0, context: context),
      body: Stack(
        children: [
          Obx(() {
            if (controller.workoutList.isNotEmpty) {
              return AnimatedListView(
                shrinkWrap: true,
                controller: scrollController,
                itemCount: controller.workoutList.length,
                padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: (isFav == true || isAssign == true) ? 16 : 4),
                itemBuilder: (context, int i) {
                  return WorkoutComponent(
                    mWorkoutModel: controller.workoutList[i],
                    isView: true,
                    onCall: () {
                      if (isFav == true) {
                        controller.workoutList.clear(); // Clear workout list
                        controller.fetchWorkoutData(); // Fetch workouts again
                      }
                    },
                  );
                },
              );
            } else {
              return NoDataScreen(mTitle:  "WorkoutNoFound").visible(!controller.isLoading.value);
            }
          }),
          Obx(() => Loader().center().visible(controller.isLoading.value)), // Show loader if loading
        ],
      ),
      // bottomNavigationBar: showBannerOnWorkouts && userStore.isSubscribe == 0 ? Container() : SizedBox(),
    );
  }
}

