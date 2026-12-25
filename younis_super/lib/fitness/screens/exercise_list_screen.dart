import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/fitness_controller/ExerciseListController.dart';
import 'package:fuodz/fitness/screens/no_data_screen.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/components/exercise_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:get/get.dart';

class ExerciseListScreen extends StatelessWidget {
  // One controller for each choice, so that "Legs" does not show the list of "Chest".
  late final ExerciseListController controller = Get.put(
    ExerciseListController(isBodyPart: isBodyPart, isLevel: isLevel, isEquipment: isEquipment, id: id),
    tag: 'exercises-$isBodyPart-$isLevel-$isEquipment-$id',
  );
  final bool? isBodyPart;
  final bool? isLevel;
  final bool? isEquipment;
  final String? mTitle;
  final int? id;

  ExerciseListScreen({this.mTitle, this.isBodyPart = false, this.isLevel = false, this.isEquipment = false, this.id});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: AppBar(
        backgroundColor: PaintColor.appBarColor,
        title: Obx(() => Text(controller.searchValue.value.isEmpty ? mTitle.validate().capitalizeFirstLetter() : '',style: TextStyle(
          color: PaintColor.textColor
        ),)),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              controller.searchValue.value = ''; // Reset search
              // Add search functionality
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Loader().center();
        }
        return Stack(
          children: [
            controller.exerciseList.isNotEmpty
                ? AnimatedListView(
              itemCount: controller.exerciseList.length,
              itemBuilder: (context, index) {
                return ExerciseComponent(mExerciseModel: controller.exerciseList[index]);
              },
            )
                : NoDataScreen(mTitle: 'No Exercises Found').visible(!controller.isLoading.value),
          ],
        );
      }),
    );
  }
}
