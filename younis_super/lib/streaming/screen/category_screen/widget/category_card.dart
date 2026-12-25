import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class CategoryCard extends StatelessWidget {
  final Category category;

  const CategoryCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: CustomOutline( 
        child: Row(
          children: [
            Image.network(
              (category.image ?? '').baseUrl,
              width: Get.width / 2.6,
              height: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return CustomUI.errorBuilder(
                    context, error, stackTrace, Get.width / 2.6, 120.0);
              },
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                margin: EdgeInsets.only(
                    bottom: 1.5,
                    top: 1.5,
                    right: TextDirection.ltr == Directionality.of(context)
                        ? 1.5
                        : 0,
                    left: TextDirection.ltr == Directionality.of(context)
                        ? 0
                        : 1.5),
                decoration: BoxDecoration(
                    // color: !isLightMode
                    //     ? ColorRes.darkJungleGreen2
                    //     : ColorRes.whiteSmoke,
                    ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      category.title ?? '',
                      style: TextStyle(fontSize: 18, fontFamily: FontRes.semiBold,color: Theme.of(context).textTheme.bodyMedium!.color,),
                    //   Theme.of(context).textTheme.titleLarge?.copyWith(
                    //       fontSize: 18, fontFamily: FontRes.semiBold),
                    ),
                    const SizedBox(height: 2),
                    RichText(
                      text: TextSpan(
                        text: '${category.totalContentCount ?? 0}',
                        style:   TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium!.color,
                            fontSize: 13,
                            fontFamily: FontRes.bold),
                        children: [
                          TextSpan(
                            text: ' Videos',
                            style:   TextStyle(
                                color: Theme.of(context).textTheme.bodyMedium!.color,
                                fontSize: 13,
                                fontFamily: FontRes.light),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      category.description ?? '',
                      style:   TextStyle(
                          color: Theme.of(context).textTheme.bodyMedium!.color,
                          fontSize: 12,
                          fontFamily: FontRes.regular),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
