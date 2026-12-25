import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';

import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/components/adMob_component.dart';
import 'package:fuodz/fitness/components/level_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/fitness_controller/view_level_controller.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/level_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_config.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ViewLevelScreen extends StatelessWidget {
  final ViewLevelController controller = Get.put(ViewLevelController()); // Initialize the controller

  @override
  Widget build(BuildContext context) {
    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMoreLevels(); // Load more levels when scrolled to the bottom
        // }
      });

    return Scaffold(
      appBar: appBarWidget( "Levels", elevation: 0, context: context),
      body: Stack(
        children: [
          Obx(() => AnimatedListView(
            controller: scrollController,
            shrinkWrap: true,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            itemCount: controller.levelList.length,
            itemBuilder: (context, index) {
              return LevelComponent(mLevelModel: controller.levelList[index]);
            },
          )),
          Obx(() => Loader().center().visible(controller.isLoading.value)), 
        ],
      ),
      // bottomNavigationBar: showBannerOnLevel && userStore.isSubscribe == 0 ? Container() : SizedBox(),
    );
  }
}

