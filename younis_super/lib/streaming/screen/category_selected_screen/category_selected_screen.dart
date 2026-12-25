import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/common/movie_series_card.dart';
import 'package:fuodz/streaming/screen/category_selected_screen/category_selected_screen_controller.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class CategorySelectedScreen extends StatelessWidget {
  final int categoryId;
  final String? title;
  final String? description;

  const CategorySelectedScreen(
      {super.key, required this.categoryId, this.title, this.description});

  @override
  Widget build(BuildContext context) {
    final controller = CategorySelectedScreenController(categoryId);
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body:  
          Column(
            children: [
              Column(
                children: [
                  SafeArea(
                    bottom: false,
                    child: Container(
                      color:  PaintColor.appBarColor,
                      height: 60, 
                      child: Stack(
                        alignment: Alignment.centerRight,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: InkWell(
                              onTap: () {
                                Get.back();
                              },
                              child: Icon(
                                Icons.arrow_back,
                                size: 22,
                                color: AppColor.shimmerBaseColor
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              title ?? '',
                              style:
                                  TextStyle(
                                    color: Theme.of(context).textTheme.bodyMedium!.color,
                                        fontFamily: FontRes.medium,
                                        fontSize: 22,
                                      ),
                            ),
                          ),
                          // Align(
                          //   alignment: Alignment.centerRight,
                          //   child: InkWell(
                          //     onTap: () {
                          //       controller.onEyeClick(
                          //           title: title, description: description);
                          //     },
                          //     child: Image.asset(
                          //       isLightMode ? AssetRes.icLightEye : AssetRes.icEye,
                          //       height: 22,
                          //       width: 22,
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                  ),
                  const DividerCommon(dividerHeight: 6),
                ],
              ),
              GetBuilder<CategorySelectedScreenController>(
                init: controller,
                builder: (controller) {
                  return Expanded(
                    child: controller.isLoading
                        ? const SizedBox()
                        : controller.contentByCategory.isEmpty
                            ? const EmptyDataWidget()
                            : ListView.builder(
                                itemCount: controller.contentByCategory.length,
                                padding: EdgeInsets.only(
                                    bottom: AppBar().preferredSize.height / 2.5),
                                itemBuilder: (context, index) {
                                  Content data =
                                      controller.contentByCategory[index];
                                  return MovieSeriesCard(
                                    data: data,
                                    isCategoryTagVisible: false,
                                    onTap: controller.onMovieCardClick,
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
