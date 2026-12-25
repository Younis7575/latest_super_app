import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/streaming/screen/saved_screen/saved_screen_controller.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/border_card.dart';
import 'package:fuodz/streaming/common/common_fun.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
 
import 'package:fuodz/streaming/common/duration_box.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/utils/color_res.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import 'package:fuodz/streaming/utils/font_res.dart';

class SavedCard extends StatelessWidget {
  final Content data;
   final Function(Content) onTap;

  const SavedCard(
      {super.key,
      required this.data,
       required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SavedScreenController>(
        init: SavedScreenController(),
        builder: (controller) {
          return InkWell(
          onTap: () => onTap(data),
          child: AspectRatio(
            aspectRatio: 3,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: BorderCard(
                inSidePadding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
                isCornerRadiusAll: true,
                isInsideCornerRadiusAll: true,
                outerCornerRadiusAll: 15,
                insideCornerRadiusAll: 13,
                child: Row(
                  children: [
                    SizedBox(
                      width: Get.width / 2.6,
                      height: double.infinity,
                      child: Stack(
                        children: [
                          Image.network(
                            (data.poster ?? '').baseUrl,
                            height: double.infinity,
                            width: Get.width / 2.5,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return CustomUI.errorBuilder(context, error, stackTrace,
                                  Get.width / 2.5, double.infinity);
                            },
                          ),
              
                          Visibility(
                            visible: data.contentType == 1,
                            child: Align(
                              alignment: Alignment.bottomRight,
                              child: DurationBox(
                                time: data.duration ?? '',
                                marginHorizontal: 5,
                                marginVertical: 5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      CommonFun.getCategoryList(
                                        data.categories ?? [],
                                      ),
                                      style: const TextStyle(
                                        color: ColorRes.bamboo,
                                        fontFamily: FontRes.semiBold,
                                        fontSize: 8,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                    Text(
                                      data.title ?? '',
                                      style: TextStyle(color: PaintColor.textColor,
                                      // Theme.of(context)
                                      //     .textTheme
                                      //     .titleLarge
                                      //     ?.copyWith(
                                            fontFamily: FontRes.semiBold,
                                            fontSize: 12,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                width: 2,
                              ),
                              InkWell(
                                onTap: () {
                                  controller.onBookmarkClick(content: data);
                                },
                                child: Container(
                                  height: 34,
                                  width: 34,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: PaintColor.tranColor,
                                  ),
                                  child: Icon(Icons.bookmark),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            data.description ?? '',
                            style: const TextStyle(
                              fontFamily: FontRes.medium,
                              fontSize: 8,
                              color: ColorRes.mountainMist,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }
    );
  }
}
