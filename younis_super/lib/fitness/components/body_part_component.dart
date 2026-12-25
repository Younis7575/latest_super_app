import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/fitness/fitness_controller/BodyPartController.dart';
import 'package:fuodz/fitness/models/body_part_response.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/models/body_part_response.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/screens/exercise_list_screen.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BodyPartComponent extends StatelessWidget {
  final bool isGrid;
  final bool isFilter;
  final BodyPartModel? bodyPartModel;
  final BodyPartController controller = Get.put(BodyPartController()); // Instantiate the controller

  BodyPartComponent({
    Key? key,
    this.bodyPartModel,
    this.isGrid = false,
    this.isFilter = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // double width = isGrid ? (context.width() - 64) / 3 : context.width() * 0.23;
    // double height = isGrid ? (context.width() - 64) / 3 : context.width() * 0.23;

    return CutCard(
      painter: SquareCard(),
      child: GestureDetector(
        onTap: () {
          if (isFilter) {
            controller.selectBodyPart(bodyPartModel!); // Select the body part
          } else {
            ExerciseListScreen(
              mTitle: bodyPartModel!.title.validate(),
              isBodyPart: true,
              id: bodyPartModel!.id.validate(),
            ).launch(context);
          }
        },
        child: Column(
          children: [
            cachedImage(
              bodyPartModel!.bodypartImage.validate(),
              // fit: BoxFit.fill,
              width: 100,
              height: 100,
            ).cornerRadiusWithClipRRect(150),
            SizedBox(height: 6),
            Obx(() {
              return Text(
                bodyPartModel!.title.validate(),
                style: primaryTextStyle(
                  size: 14,
                  color: controller.selectedBodyPart.value == bodyPartModel
                      ? primaryColor
                      : Get.isDarkMode ? Colors.white : Colors.black,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              );
            }),
          ],
        ),
      ),
    );
  }
}
