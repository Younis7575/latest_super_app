import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/components/blog_component.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/fitness_controller/view_all_blog_controller.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'no_data_screen.dart';
import 'package:get/get.dart';

class ViewAllBlogScreen extends StatelessWidget {
  static String tag = '/ViewAllBlogScreen';
  final bool? isFeatured;

  ViewAllBlogScreen({this.isFeatured = false});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ViewAllBlogController(isFeatured!)); // Initialize the controller

    ScrollController scrollController = ScrollController()
      ..addListener(() {
        // Load more blogs when reaching the bottom
        // if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
        //   controller.loadMoreBlogs();
        // }
      });

    return Scaffold(
      appBar: appBarWidget(isFeatured! ?  "TopFitnessReads" :  "TrendingBlogs", context: context),
      body: Stack(
        children: [
          Obx(() => AnimatedListView(
            shrinkWrap: true,
            controller: scrollController,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            itemCount: controller.mBlogList.length,
            itemBuilder: (context, index) {
              return BlogComponent(mBlogModel: controller.mBlogList[index]);
            },
          )),
          Obx(() => controller.mBlogList.isEmpty && !controller.isLoading.value
              ? NoDataScreen(mTitle:  "BlogNoFound").visible(!controller.isLoading.value)
              : SizedBox()),
          Obx(() => Loader().center().visible(controller.isLoading.value)),
        ],
      ),
    );
  }
}

