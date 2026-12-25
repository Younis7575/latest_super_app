import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/fitness_controller/view_diet_category_controller.dart';
import 'package:fuodz/fitness/screens/view_all_diet.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/components/diet_category_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_wrap.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/category_diet_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ViewDietCategoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ViewDietCategoryController()); // Initialize controller

    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // Load more diet categories when reaching the bottom
        // if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMoreDietCategories();
        // }
      });

    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: appBarWidget(
         "Diet Categories",
        textColor: blackColor,
        elevation: 0,
        color: Colors.white,
        context: context,
      ),
      body: Stack(
        children: [
          Obx(() { 
            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.only(bottom: 16, top: 4),
              child: AnimatedWrap(
                runSpacing: 2,
                spacing: 16,
                children: List.generate(controller.dietCategoryList.length, (index) {
                  return DietCategoryComponent(
                    mCategoryDietModel: controller.dietCategoryList[index],
                    isGrid: true,
                    onCall: () {
                      ViewAllDiet(
                        mTitle: controller.dietCategoryList[index].title.validate(),
                        isCategory: true,
                        mCategoryId: controller.dietCategoryList[index].id,
                      ).launch(context);
                    },
                  );
                }),
              ).paddingSymmetric(horizontal: 16),
            );
          }),
          Obx(() => Loader().center().visible(controller.isLoading.value)), // Show loader if loading
        ],
      ),
    );
  }
}

