import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/fitness_controller/blog_controller.dart';
import 'package:fuodz/fitness/components/blog_component.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/components/featured_blog_component.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_wrap.dart';
import 'package:fuodz/fitness/extensions/app_text_field.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'no_data_screen.dart';
import 'package:get/get.dart';

class BlogScreen extends StatelessWidget {
  final BlogController controller = Get.put(BlogController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Blog')),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Loader().center();
        }

        return Stack(
          children: [
            SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Column(
                children: [
                  AppTextField(
                    controller: controller.searchController,
                    textFieldType: TextFieldType.OTHER,
                    isValidationRequired: false,
                    autoFocus: false,
                    suffix: _getClearButton(),
                    decoration: defaultInputDecoration(context, label: 'Search'),
                  ).paddingSymmetric(horizontal: 16),
                  _buildBlogList(),
                ],
              ),
            ),
            NoDataScreen(
              mTitle: 'No Results Found',
            ).visible(controller.featuredBlogList.isEmpty && controller.otherBlogList.isEmpty),
          ],
        );
      }),
    );
  }

  Widget _buildBlogList() {
    return Column(
      children: [
        AnimatedWrap(
          runSpacing: 8,
          spacing: 8,
          children: controller.featuredBlogList.map((blog) {
            return FeaturedBlogComponent(mBlogModel: blog);
          }).toList(),
        ),
        AnimatedWrap(
          runSpacing: 8,
          spacing: 8,
          children: controller.otherBlogList.map((blog) {
            return BlogComponent(mBlogModel: blog);
          }).toList(),
        ),
        // Add search results list similarly...
      ],
    ).paddingSymmetric(horizontal: 16);
  }

  Widget _getClearButton() {
    return IconButton(
      onPressed: () {
        controller.searchController.clear();
        controller.searchBlogList.clear();
        controller.fetchBlogs(); // Reset to original blog list
      },
      icon: Icon(Icons.clear),
    );
  }
}
