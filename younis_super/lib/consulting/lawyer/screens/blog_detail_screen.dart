import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/streaming/common/common_ui.dart';

import 'package:get/get.dart';
import 'package:fuodz/betting/app/components/extension.dart';

import '../../api_services/urls.dart';

import 'package:fuodz/consulting/lawyer/controllers/all_blogs_controller.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../../widgets/appbar_widget.dart';

// ignore: must_be_immutable
class BlogDetailScreen extends StatelessWidget {
  BlogDetailScreen({super.key});
  final logic = Get.put(AllBlogsController());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(
      builder: (generalController) {
        return GetBuilder<AllBlogsController>(
          builder: (allBlogsPostsController) {
            return Scaffold(
          backgroundColor: Colors.black,
              appBar: PreferredSize(
                preferredSize: const Size.fromHeight(56),
                child: AppBarWidget(
                  leadingIcon: Icons.arrow_left,
                  leadingOnTap: () {
                    Get.back();
                  },
                  richTextSpan:   TextSpan(
                    text: 'Blog Detail',
                    style: TextStyle(color: AppColor.shimmerBaseColor,fontSize: 14),
                    children: <TextSpan>[],
                  ),
                ),
              ),
              body: !allBlogsPostsController.allBlogsPostsLoader
                  ? Loader()
                  : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            allBlogsPostsController
                                        .selectedBlogsPostsForView
                                        .image
                                        ?.length
                                        .toString !=
                                    'null'
                                ? Image(
                                    image: NetworkImage(
                                        "$mediaUrl${allBlogsPostsController.selectedBlogsPostsForView.image}"),
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 200.h,
                                  )
                                : Icon(Icons.event),
                            const SizedBox(height: 18),
                            Text(
                              // "Blog post title here Lorum Ipsum Dollar sit emit",
                              "${allBlogsPostsController.selectedBlogsPostsForView.name}",
                              style: AppTextStyle.head5TextStyle(context),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              // "Lawyer Title",
                              "${allBlogsPostsController.selectedBlogsPostsForView.lawyerName}",
                              textAlign: TextAlign.start,
                              style: AppTextStyle.head5TextStyle(context),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              // "25th March, 2023",
                              "${allBlogsPostsController.selectedBlogsPostsForView.createdAt?.split(",").first}",
                              textAlign: TextAlign.start,
                              style: AppTextStyle.head3TextStyle(context),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              // "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam vitae arcu ac elit dapibus pharetra. Aliquam magna elit, porttitor a elementum Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam vitae arcu ac elit dapibus pharetra. Aliquam magna elit, porttitor a elementum Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam vitae arcu ac elit dapibus pharetra. Aliquam magna elit, porttitor a elementum Lorem ipsum dolor sit amet, consectetur adipiscing elit. Nullam vitae arcu ac elit dapibus pharetra. Aliquam magna elit, porttitor a elementum",
                              "${allBlogsPostsController.selectedBlogsPostsForView.description}",
                              style: AppTextStyle.head3TextStyle(context),
                            ),
                            const SizedBox(height: 18),
                          ],
                        ),
                      ),
                    ),
            );
          },
        );
      },
    );
  }
}
