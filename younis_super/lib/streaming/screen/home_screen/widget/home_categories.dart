
import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/border_card.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/category_screen/category_screen.dart';
import 'package:fuodz/streaming/screen/category_selected_screen/category_selected_screen.dart';
import 'package:fuodz/streaming/utils/extension.dart'; 

class HomeCategories extends StatelessWidget {
  final List<Category> category;

  const HomeCategories({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: category.isNotEmpty,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Category',
                  style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color,),
                ),
                Visibility(
                  visible: category.length.toInt() >= 3,
                  child: InkWell(
                    onTap: () {
                      Get.to(() => const CategoryScreen());
                    },
                    child: Text(
                      'See All',
                      style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color,),
                    ),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 62,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              itemCount: category.length,
              itemBuilder: (context, index) {
                Category c = category[index];
                return InkWell(
                  onTap: () {
                    Get.to(() => CategorySelectedScreen(
                          categoryId: c.id ?? -1,
                          title: c.title,
                          description: c.description,
                        ));
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: CutCard(
                      painter: RectangleCard(),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            Image.network((c.image ?? '').baseUrl,
                                fit: BoxFit.cover, width: 62, height: 62,
                                errorBuilder: (context, error, stackTrace) {
                              return CustomUI.errorBuilder(
                                  context, error, stackTrace, 62, 62);
                            }),
                            BorderCard(
                              outerMargin: EdgeInsets.zero,
                              isCornerRadiusAll: false,
                              inSidePadding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              borderPadding: const EdgeInsets.only(
                                top: 1.5,
                                right: 1.5,
                                left: 1.5,
                                bottom: 1.5,
                              ),
                                    
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.title ?? '',
                                    style: TextStyle(fontSize: 20, color:Theme.of(context).textTheme.bodyMedium!.color,),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  RichText(
                                    text: TextSpan(
                                      text: '${c.totalContentCount ?? 0}',
                                      style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color,),
                                      children: [
                                        TextSpan(
                                          text: ' Videos',
                                          style: TextStyle(color:Theme.of(context).textTheme.bodyMedium!.color,),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
