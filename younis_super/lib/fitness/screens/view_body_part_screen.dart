import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/components/body_part_component.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/components/adMob_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_wrap.dart';
import 'package:fuodz/fitness/fitness_controller/view_body_part_controller.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/body_part_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_config.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ViewBodyPartScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ViewBodyPartController()); // Initialize controller

    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // Load more body parts when reaching the bottom
        // if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMoreBodyParts();
        // }
      });

    return Scaffold(
      appBar: appBarWidget( "BodyPartExercise", elevation: 0, context: context),
      body: Stack(
        children: [
          Obx(() { // Using Obx to reactively update UI
            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.only(bottom: 16, top: 20, right: 16, left: 16),
              child: AnimatedWrap(
                runSpacing: 18,
                spacing: 16,
                children: List.generate(controller.bodyPartList.length, (index) {
                  return BodyPartComponent(bodyPartModel: controller.bodyPartList[index], isGrid: true);
                }),
              ),
            );
          }),
          Obx(() => Loader().center().visible(controller.isLoading.value)), // Show loader if loading
        ],
      ),
      // bottomNavigationBar: showBannerOnBodyPart && userStore.isSubscribe == 0
      //     ? Container()
      //     : SizedBox(),
    );
  }
}
