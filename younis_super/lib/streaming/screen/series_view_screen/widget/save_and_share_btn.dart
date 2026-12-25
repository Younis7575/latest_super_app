import 'package:flutter/material.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/utils/asset_res.dart';
import 'package:fuodz/streaming/screen/saved_screen/saved_screen_controller.dart';
import 'package:get/get.dart';

class SaveAndShareBtn extends StatelessWidget {
  final Content data;

  const SaveAndShareBtn({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SavedScreenController>(
        init: SavedScreenController(),
        builder: (controller) {
          return Column(
            children: [
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      controller.onBookmarkClick(content: data);
                    },
                    child: Container(
                      height: 35,
                      width: 35,
                      padding: const EdgeInsets.all(5),
                      child: Image.asset(
                        controller.savedList
                                .where((Content e) =>
                                    e.id.toString() == data.id.toString())
                                .isEmpty
                            ? AssetRes.icBookmark
                            : AssetRes.icBookmarkFill,
                        color: Theme.of(context).iconTheme.color,
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  // InkWell(
                  //   onTap: () {
                  //     onShareBtnClick(data);
                  //   },
                  //   child: Container(
                  //     height: 47,
                  //     width: 47,
                  //     padding: const EdgeInsets.all(12),
                  //     decoration: BoxDecoration(
                  //       color: isLightMode
                  //           ? ColorRes.whiteSmoke
                  //           : ColorRes.darkJungleGreen,
                  //     ),
                  //     child: Image.asset(
                  //       isLightMode ? AssetRes.icLightShare : AssetRes.icShare,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 5),
            ],
          );
        });
  }
}
