import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/streaming/common/common_ui.dart';

import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/home_screen/widget/home_action_btn.dart';
import 'package:fuodz/streaming/screen/saved_screen/saved_screen_controller.dart';
import 'package:fuodz/streaming/utils/asset_res.dart';
import 'package:fuodz/streaming/utils/extension.dart';
import 'package:get/get.dart';

import '../../../../constants/app_text_styles.dart';

class HomeView extends StatelessWidget {
  final double index;
  final double currentPage;
  final Content data;

  const HomeView(
      {super.key,
      required this.index,
      required this.currentPage,
      required this.data});

  @override
  Widget build(BuildContext context) {
    double diff = index - currentPage;
    double scaleValue = 1 + diff.abs() * 0.05;
    double gauss = exp(
      -(pow((diff.abs() - 0.5), 2) / 0.08),
    );
    double distance = 20;

    return GetBuilder<SavedScreenController>(
        init: SavedScreenController(),
        builder: (controller) {
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 3, scaleValue)
              ..setEntry(0, 3, distance * gauss * diff.sign),
            alignment: FractionalOffset.center,
            child: CutCard(
              painter: RectangleCard(),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Stack(
                  children: [
                    Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Image.network(
                          (data.poster ?? '').baseUrl,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return CustomUI.errorBuilder(
                              context,
                              error,
                              stackTrace,
                              double.infinity,
                              double.infinity,
                            );
                          },
                        ),
                        Image.asset(
                          AssetRes.bottomShadow,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Spacer(),
                        CustomOutline( 
                          child: Row(
                            children: [
                              const HomeActionBtn(iconData: Icons.bookmark),
                              const SizedBox(
                                width: 10,
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data.title ?? '',
                                      style:TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      data.description ?? '',
                                      style:TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              HomeActionBtn(
                                iconData: controller.savedList
                                        .where((Content e) =>
                                            e.id.toString() == data.id.toString())
                                        .isEmpty
                                    ? Icons.bookmark
                                    : Icons.collections_bookmark,
                                onTap: () {
                                  controller.onBookmarkClick(content: data);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          );
        });
  }
}
