import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/vendor/widgets/states/empty.state.dart';
import 'package:get/get.dart';
import 'package:fuodz/streaming/common/top_bar.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';
import 'package:fuodz/streaming/screen/saved_screen/saved_screen_controller.dart';
import 'package:fuodz/streaming/screen/saved_screen/widget/saved_card.dart';
import 'package:fuodz/streaming/screen/saved_screen/widget/shimmer_saved_card.dart';

import '../../../constants/app_images.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = SavedScreenController();
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      body:  
          Column(
            children: [
              TopBar(
                title: 'Bookmark',
              ),
              GetBuilder<SavedScreenController>(
                init: controller,
                builder: (con) {
                  return Expanded(
                    child: con.isApiCall
                        ? const ShimmerSavedCard()
                        : con.savedList.isEmpty
                        ? EmptyState(
                      imageUrl: AppImages.vendor,
                      title: "No Bookmark Movie".tr,
                      description: "Bookmark movies will be shown here ".tr,
                    )// Changed this line
                        : ListView.builder(
                      itemCount: con.savedList.length,
                      padding: EdgeInsets.zero,
                      itemBuilder: (context, index) {
                        Content data =
                        con.savedList.reversed.toList()[index];
                        return SavedCard(
                            data: data, onTap: con.onSavedCardClick);
                      },
                    ),
                  );
                },
              )
            ],
          ),
     
    );
  }
}

