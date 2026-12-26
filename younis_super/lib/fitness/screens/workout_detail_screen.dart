import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/components/exercise_day_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/fitness_controller/WorkoutDetailController.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/workout_detail_response.dart';
import 'package:get/get.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/extension_util/list_extensions.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:fuodz/fitness/components/exercise_day_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';

class WorkoutDetailScreen extends StatelessWidget {
  final int? id;
  final WorkoutDetailModel? mWorkoutModel;
  final WorkoutDetailController controller = Get.put(WorkoutDetailController());

  WorkoutDetailScreen({this.id, this.mWorkoutModel});

  @override
  Widget build(BuildContext context) {
    controller.init(id);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Get.theme.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
        systemNavigationBarIconBrightness: Get.theme.brightness == Brightness.dark ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: PaintColor.appBarColor,
        body: Obx(
              () {
            if (controller.isLoading.value) {
              return Center(child: CircularProgressIndicator());
            }

            return Stack(
              children: [
                if (mWorkoutModel != null)
                  DefaultTabController(
                  
                    length: controller.mWorkoutDayList.length,
                    initialIndex: controller.currentTabIndex.value,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Background and Workout Details
                        _buildWorkoutBackground(context),

                        // Draggable Sheet with Workout Info
                        DraggableScrollableSheet(
                          initialChildSize: 0.65,
                          minChildSize: 0.65,
                          maxChildSize: 0.9,
                          builder: (context, scrollController) => _buildWorkoutInfo(scrollController),
                        )
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildWorkoutBackground(BuildContext context) {
    return Positioned(
      top: 0,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Image.network(
                mWorkoutModel!.workoutImage.validate(),
                // width: context.width(),
                // height: context.height() * 0.39,
                fit: BoxFit.cover,
              ),
              Container(
                // width: context.width(),
                // height: context.height() * 0.39,
                color: Colors.black.withOpacity(0.5),
              ),
            ],
          ),
          Positioned(
            top: context.statusBarHeight,
            left: 0,
            child: Column(
              children: [
                IconButton(
                  onPressed: () {
                    Get.back();
                  },
                  icon: Icon(
                    Octicons.chevron_left,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            top: context.statusBarHeight + 8,
            child: InkWell(
              onTap: () {
                controller.toggleFavorite();
              },
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black54,
                ),
                padding: EdgeInsets.all(5),
                child: Icon(
                  controller.mWorkoutDetailModel.value.isFavourite == 1
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            bottom: 42,
            child: Text(
              mWorkoutModel!.title.capitalizeFirstLetter().toString(),
              style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutInfo(ScrollController scrollController) {
    return Container(
      width: Get.width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(20.0), topRight: Radius.circular(20.0)),
        color:  PaintColor.bgColor,
      ),
      child: SingleChildScrollView(
        controller: scrollController,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _mData(Icons.directions_run, mWorkoutModel!.workoutTypeTitle.validate(), "Workout Type"),
                _mData(Icons.star, mWorkoutModel!.levelTitle.validate(), "Level"),
              ],
            ).paddingSymmetric(horizontal: 32),
            Divider(indent: 16, endIndent: 16,color: PaintColor.appBarColor,),
            SizedBox(height: 10),
            Column(
              children: [
                Container(
                  child: Text(
                    controller.mWorkoutDetailModel.value.description.validate(),
                    style: TextStyle(color: Colors.grey),
                  ),
                ).paddingSymmetric(horizontal: 16).visible(!controller.mWorkoutDetailModel.value.description.isEmptyOrNull),
                SizedBox(height: 20),
                TabBar(
                  indicatorColor: SuperLook.mark,
                  unselectedLabelStyle: TextStyle(color: Colors.grey),
                  labelStyle: TextStyle(fontWeight: FontWeight.bold),
                  labelColor: SuperLook.mark,
                  labelPadding: EdgeInsets.only(bottom: 8),
                  unselectedLabelColor: Colors.grey,
                  onTap: (index) {
                    controller.setCurrentTabIndex(index);
                  },
                  tabs: List.generate(
                    controller.mWorkoutDayList.length,
                        (index) => Tab(text: controller.mWorkoutDayList[index].id.toString()),
                  ),
                ),
              ],
            ).paddingSymmetric(horizontal: 16),
            AnimatedListView(
              itemCount: controller.mDayExerciseList.length,
              itemBuilder: (context, index) {
                List<String> mSets = [];

                // Assuming sequence is a List of Exercise or similar model
                final exerciseTitle = controller.mDayExerciseList[index].exerciseTitle; // Adjust this based on your actual model type

                // Check if sequenceList is not null and is a List
                // if (exerciseTitle is List) {
                //   for (var element in exerciseTitle) {
                //     // Assuming element has 'sets' and 'reps' properties
                //     mSets.add('${element.sets} x ${element.reps} Reps');
                //   }
                // }

                return ExerciseDayComponent(
                  mDayExerciseModel: controller.mDayExerciseList[index],
                  mSets: mSets,
                );
              },
            ).paddingOnly(bottom: 80),


          ],
        ),
      ),
    );
  }

  Widget _mData(IconData icon, String value, String title) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: PaintColor.iconColor2,
        ),
        SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: Colors.grey, fontSize: 12)),
            Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
      ],
    );
  }
}



