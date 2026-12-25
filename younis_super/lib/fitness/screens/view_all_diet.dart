import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/components/featured_diet_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/fitness_controller/view_all_diet_controller.dart'; 
import 'no_data_screen.dart';
import 'package:get/get.dart';

class ViewAllDiet extends StatelessWidget {
  final bool? isFeatured;
  final bool? isCategory;
  final int? mCategoryId;
  final String? mTitle;
  final bool? isAssign;
  final bool? isFav;

  ViewAllDiet({
    this.isFeatured = false,
    this.isCategory,
    this.mCategoryId,
    this.mTitle,
    this.isFav = false,
    this.isAssign = false,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ViewAllDietController(
      isFeatured: isFeatured,
      isCategory: isCategory,
      mCategoryId: mCategoryId,
      isAssign: isAssign,
      isFav: isFav,
    ));

    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // Load more diets when reaching the bottom
        // if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMoreDiets();
        // }
      });

    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: isAssign == true || isFav == true
          ? PreferredSize(preferredSize: Size.fromHeight(0), child: SizedBox())
          : appBarWidget(mTitle.validate(), context: context),
      body: Stack(
        children: [
          Obx(() {
            return controller.mDietList.isNotEmpty
                ? AnimatedListView(
              controller: scrollController,
              itemCount: controller.mDietList.length,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: isFav == true || isAssign == true ? 16 : 8),
              shrinkWrap: true,
              itemBuilder: (context, index) {
                return FeaturedDietComponent(
                  isList: true,
                  mDietModel: controller.mDietList[index],
                  onCall: () {
                    if (isFav == true) {
                      controller.mDietList.clear();
                      controller.fetchDietData();
                    }
                  },
                );
              },
            )
                : NoDataScreen(mTitle:  "ResultNoFound").visible(!controller.isLoading.value);
          }),
          Obx(() => Loader().center().visible(controller.isLoading.value)),
        ],
      ),
      // bottomNavigationBar: showBannerAdOnDiet && userStore.isSubscribe == 0
      //     ? Container()
      //     : SizedBox(),
    );
  }
}

