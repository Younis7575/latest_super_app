import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/common/top_bar.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/category_screen/category_screen_controller.dart';
import 'package:fuodz/streaming/screen/category_screen/widget/category_card.dart';
import 'package:fuodz/streaming/screen/category_selected_screen/category_selected_screen.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CategoryScreenController();
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body:  
          Column(
            children: [
              TopBar(title: 'Categories', isBackBtnVisible: true),
              GetBuilder<CategoryScreenController>(
                init: controller,
                builder: (controller) {
                  return Expanded(
                    child: controller.isLoading
                        ? const SizedBox()
                        : controller.categories.isEmpty
                            ? const EmptyDataWidget()
                            : ListView.builder(
                                controller: controller.scrollController,
                                itemCount: controller.categories.length,
                                padding: EdgeInsets.only(
                                    bottom: AppBar(
                                      backgroundColor: PaintColor.appBarColor,
                                    ).preferredSize.height / 2.5),
                                itemBuilder: (context, index) {
                                  Category data = controller.categories[index];
                                  return InkWell(
                                    onTap: () {
                                      Get.to(
                                        () => CategorySelectedScreen(
                                            categoryId: data.id ?? -1,
                                            title: data.title,
                                            description: data.description),
                                      );
                                    },
                                    child: CategoryCard(category: data),
                                  );
                                },
                              ),
                  );
                },
              ),
            ],
          ),
       
    );
  }
}
