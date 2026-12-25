import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/components/product_category_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_wrap.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/fitness_controller/view_product_category_controller.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/product_category_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ViewProductCategoryScreen extends StatelessWidget {
  const ViewProductCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ViewProductCategoryController controller = Get.put(ViewProductCategoryController()); // Initialize the controller

    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMoreCategories(); // Load more categories when scrolled to the bottom
        // }
      });

    return Scaffold(
      appBar: appBarWidget( "Product Categories", elevation: 0, context: context),
      body: Stack(
        children: [
          Obx(() => SingleChildScrollView(
            controller: scrollController,
            padding: EdgeInsets.only(bottom: 16, top: 8),
            child: AnimatedWrap(
              runSpacing: 16,
              spacing: 16,
              children: List.generate(controller.productCategoryList.length, (index) {
                return ProductCategoryComponent(
                  mProductCategoryModel: controller.productCategoryList[index],
                  isGrid: true,
                );
              }),
            ).paddingSymmetric(horizontal: 16),
          )),
          Obx(() => Loader().center().visible(controller.isLoading.value)), // Show loader if loading
        ],
      ),
    );
  }
}

