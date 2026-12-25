import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/fitness_controller/BlogDetailController.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_config.dart';
import 'package:fuodz/fitness/models/blog_response.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:get/get.dart';




class BlogDetailScreen extends StatelessWidget {
  final BlogModel? mBlogModel;

  BlogDetailScreen({this.mBlogModel});

  final BlogDetailController blogController = Get.put(BlogDetailController());

  @override
  Widget build(BuildContext context) {
    // Request object to pass to API call
    final Map req = {"id": mBlogModel!.id};

    // Fetch blog details when the screen is initialized
    blogController.fetchBlogDetails(req);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Get.isDarkMode ? Brightness.light : Brightness.dark,
        systemNavigationBarIconBrightness: Get.isDarkMode ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        body: Stack(
          children: [
            Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: 0,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Hero(
                        tag: mBlogModel!,
                        transitionOnUserGestures: true,
                        child: cachedImage(mBlogModel!.postImage.validate(),  fit: BoxFit.fill),
                      ),
                      // mBlackEffect(context.width(), context.height() * 0.37, radiusValue: 0),
                      Positioned(
                          top: context.statusBarHeight + 8,
                          left: 8,
                          child: Icon(
                            Get.locale?.languageCode == 'ar' ? MaterialIcons.arrow_forward_ios : Octicons.chevron_left,
                            color: Colors.white,
                            size: 28,
                          ).onTap(() {
                            Navigator.pop(context);
                          })),
                      Positioned(
                        top: context.statusBarHeight + 55,
                        left: 16,
                        child: Container(
                          decoration: boxDecorationWithRoundedCorners(backgroundColor: whiteColor.withOpacity(0.4), borderRadius: radius(8)),
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                WidgetSpan(
                                  child: Icon(Icons.access_time_outlined, color: Colors.white, size: 16).paddingRight(4),
                                ),
                                TextSpan(text: parseDocumentDate(DateTime.parse(mBlogModel!.datetime.validate())), style: secondaryTextStyle(color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 40,
                        child: Text(mBlogModel!.title.validate(), style: boldTextStyle(color: Colors.white, size: 18), maxLines: 2, overflow: TextOverflow.ellipsis),
                      )
                    ],
                  ),
                ),
                DraggableScrollableSheet(
                  initialChildSize: 0.65,
                  minChildSize: 0.65,
                  maxChildSize: 0.9,
                  builder: (context, scrollController) => Container(
                    // width: context.width(),
                    decoration: boxDecorationWithRoundedCorners(
                      borderRadius: radiusOnly(topLeft: 20.0, topRight: 20.0),
                      backgroundColor: context.scaffoldBackgroundColor,
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController, // Rename controller here
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (mBlogModel!.tagsName!.isNotEmpty)
                            Wrap(
                              runSpacing: 8,
                              spacing: 8,
                              children: List.generate(
                                mBlogModel!.tagsName!.length,
                                    (index) {
                                  return GestureDetector(
                                    onTap: () {
                                      // Tag click logic if needed
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: boxDecorationWithRoundedCorners(
                                          // backgroundColor: Get.isDarkMode ? context.cardColor : Colors.white,
                                          borderRadius: radius(24),
                                          border: Border.all(width: 0.3, color: primaryColor)),
                                      child: Text(
                                        mBlogModel!.tagsName![index].title.validate(),
                                        style: secondaryTextStyle(color: primaryColor),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ).paddingOnly(left: 16, bottom: 16, top: 16),
                          // Reactive description
                          Obx(() {
                            if (blogController.isLoading.value) {
                              return Center(child: CircularProgressIndicator()).paddingAll(16);
                            } else if (blogController.mBlog.value != null) {
                              return Container(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: htmlWidget(context, blogController.mBlog.value!.description.validate(), textPrimaryColorGlobal, primaryTextStyle()),
                              );
                            } else {
                              return Center(child: Text('Failed to load blog details.'));
                            }
                          }),
                          16.height,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Obx(() {
              return Loader().center().visible(blogController.isLoading.value);
            }),
          ],
        ),
      ),
    );
  }
}
