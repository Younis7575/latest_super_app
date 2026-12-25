import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/fitness_controller/blog_controller.dart';
import 'package:fuodz/fitness/models/blog_response.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:get/get.dart';

class BlogComponent extends StatelessWidget {
  final BlogModel? mBlogModel;

  BlogComponent({this.mBlogModel});

  // Create an instance of the BlogController
  final BlogController blogController = Get.put(BlogController());

  @override
  Widget build(BuildContext context) {
    return Container(
      // decoration: appStore.isDarkMode
      //     ? boxDecorationWithRoundedCorners(borderRadius: radius())
      //     : boxDecorationRoundedWithShadow(defaultRadius.toInt()),
      padding: EdgeInsets.fromLTRB(10, 10, 10, 8),
      margin: EdgeInsets.only(bottom: 8, top: 8),
      child: GestureDetector(
        onTap: () {
          // Use the controller to navigate
          // blogController.navigateToBlogDetail(mBlogModel!);
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: mBlogModel!,
              transitionOnUserGestures: true,
              child: cachedImage(
                mBlogModel!.postImage.validate(),
                width: 70,
                height: 70,
                fit: BoxFit.cover,
              ).cornerRadiusWithClipRRect(12),
            ),
            12.width,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                4.height,
                Text(
                  mBlogModel!.title.validate(),
                  style: boldTextStyle(size: 14),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                10.height,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(MaterialIcons.access_time, size: 16, color: textSecondaryColorGlobal),
                    4.width,
                    Text(
                      parseDocumentDate(DateTime.parse(mBlogModel!.datetime.validate())),
                      style: secondaryTextStyle(),
                    ),
                    16.width,
                    Container(
                      height: 6,
                      width: 6,
                      decoration: boxDecorationWithRoundedCorners(
                          boxShape: BoxShape.circle, backgroundColor: textSecondaryColorGlobal),
                    ),
                    8.width,
                    Text(
                      mBlogModel!.categoryName!.first.title.validate(),
                      style: secondaryTextStyle(),
                    ),
                  ],
                ),
                2.height,
              ],
            ).expand()
          ],
        ),
      ),
    );
  }
}
