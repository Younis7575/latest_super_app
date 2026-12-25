import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/fitness_controller/view_all_product_controller.dart';
import 'package:fuodz/fitness/screens/no_data_screen.dart';
import 'package:fuodz/fitness/components/product_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_wrap.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/utils/app_config.dart';

import 'package:get/get.dart';

class ViewAllProductScreen extends StatelessWidget {
  final bool? isCategory;
  final int? id;
  final String? title;

  const ViewAllProductScreen({super.key, this.isCategory = false, this.title, this.id});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ViewAllProductController(isCategory: isCategory, id: id)); // Initialize controller

    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // Load more products when reaching the bottom
        // if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMoreProducts();
        // }
      });

    return Scaffold(
      appBar: appBarWidget(
          isCategory == true ? title.toString() :  "Products",
          elevation: 0,
          context: context),
      body: Stack(
        children: [
          Obx(() { // Using Obx to reactively update UI
            return controller.mProductList.isNotEmpty
                ? SingleChildScrollView(
              controller: scrollController,
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.only(bottom: 16, top: 4),
              child: AnimatedWrap(
                runSpacing: 16,
                spacing: 16,
                children: List.generate(controller.mProductList.length, (index) {
                  return ProductComponent(
                    mProductModel: controller.mProductList[index],
                    onCall: () {
                      controller.fetchAllProductData(); // Refresh data
                    },
                  );
                }),
              ).paddingSymmetric(horizontal: 16),
            )
                : NoDataScreen(mTitle:  "ResultNoFound")
                .center()
                .visible(!controller.isLoading.value); // Show no data screen if loading is not in progress
          }),
          Obx(() => Loader().center().visible(controller.isLoading.value)), // Show loader if loading
        ],
      ),
      // bottomNavigationBar: showBannerOnProduct && userStore.isSubscribe == 0
      //     ? Container()
      //     : SizedBox(),
    );
  }
}

