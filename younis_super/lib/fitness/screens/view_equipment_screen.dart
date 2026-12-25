import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';

import 'package:fuodz/fitness/components/equipment_component.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/components/adMob_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_wrap.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/fitness_controller/view_equipment_controller.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/equipment_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_config.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ViewEquipmentScreen extends StatelessWidget {
  final ViewEquipmentController controller = Get.put(ViewEquipmentController()); // Initialize controller

  @override
  Widget build(BuildContext context) {
    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMoreEquipment(); // Load more data when scrolled to the bottom
        // }
      });

    return Scaffold(
      appBar: appBarWidget( "Equipment Exercises", elevation: 0, context: context),
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Obx(() => SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.all(16),
            child: AnimatedWrap(
              runSpacing: 16,
              spacing: 16,
              children: List.generate(controller.equipmentList.length, (index) {
                return EquipmentComponent(
                  isGrid: true,
                  mEquipmentModel: controller.equipmentList[index],
                );
              }),
            ),
          )),
          Obx(() => Loader().center().visible(controller.isLoading.value)), // Show loader if loading
        ],
      ),
      // bottomNavigationBar:
      // showBannerOnEquipment && userStore.isSubscribe == 0 ? Container() : SizedBox(),
    );
  }
}

