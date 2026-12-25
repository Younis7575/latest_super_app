import 'package:flutter/material.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import '../../api_services/post_service.dart';
import '../../api_services/urls.dart';
import '../../config/app_colors.dart';
import '../../config/app_text_styles.dart';
import 'package:fuodz/consulting/lawyer/controllers/all_blogs_controller.dart';
import 'package:fuodz/consulting/user/controllers/general_controller.dart';
import '../repositories/all_blogs_repo.dart';
import '../routes.dart';
import '../../widgets/appbar_widget.dart';
import '../../widgets/button_widget.dart';

class QuickBuyServicesScreen extends StatefulWidget {
  const QuickBuyServicesScreen({super.key});

  @override
  State<QuickBuyServicesScreen> createState() => QuickBuyServicesScreenState();
}

class QuickBuyServicesScreenState extends State<QuickBuyServicesScreen> {
  final logic = Get.put(AllBlogsController());
  // final List numbers = List.generate(30, (index) => "Item $index");

  @override
  void initState() {
    super.initState();
    postMethod(
        context, '$getAllBlogsPosts?page=1', null, false, getAllBlogsPostsRepo);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GeneralController>(builder: (generalController) {
      return GetBuilder<AllBlogsController>(builder: (allBlogsPostsController) {
        return Scaffold(
          backgroundColor: AppColors.white,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: AppBarWidget(
               leadingIcon: Icons.arrow_left,
              leadingOnTap: () {
                Get.back();
              },
              richTextSpan: const TextSpan(
                text: 'Quick Buy Services',
                style: AppTextStyles.appbarTextStyle2,
                children: <TextSpan>[],
              ),
            ),
          ),
          body: !allBlogsPostsController.allBlogsPostsLoader
              ? Loader()
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      GridView.count(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
                        crossAxisCount: 2,
                        crossAxisSpacing: 18.0,
                        mainAxisSpacing: 12.0,
                        childAspectRatio: 0.7,
                        shrinkWrap: true,
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: List.generate(
                          allBlogsPostsController
                              .blogsPostsListForPagination.length,
                          (index) {
                            return InkWell(
                              onTap: () {
                                allBlogsPostsController
                                    .updateSelectedBlogsPostsForView(
                                        allBlogsPostsController
                                                .blogsPostsListForPagination[
                                            index]);

                                Get.toNamed(PageRoutes.blogDetailScreen);
                              },
                              child: Container(
                                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                                decoration: BoxDecoration(
                                    border: Border.all(
                                        color: AppColors.primaryColor,
                                        width: 1.5),
                                    borderRadius: BorderRadius.circular(10)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Center(
                                      child: allBlogsPostsController
                                                  .blogsPostsListForPagination[
                                                      index]
                                                  .image
                                                  ?.length
                                                  .toString !=
                                              'null'
                                          ? Image(
                                              image: NetworkImage(
                                                  "$mediaUrl${allBlogsPostsController.blogsPostsListForPagination[index].image}"),
                                              fit: BoxFit.cover,
                                              height: 160.h,
                                              width: 160.0,
                                            )
                                          :  Icon(Icons.event),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      // "Blog post title here",
                                      "${allBlogsPostsController.blogsPostsListForPagination[index].name}",
                                      textAlign: TextAlign.start,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.bodyTextStyle2,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Text(
                                          "Start from \$10",
                                          style: AppTextStyles.bodyTextStyle3,
                                        ),
                                        SizedBox(width: 8.0),
                                        Container(
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: AppColors.primaryColor,
                                                  width: 2)),
                                          child:Icon(Icons.arrow_right)
                                          //  ImageIcon(
                                          //   AssetImage( 
                                          //       "assets/icons/Expand_right.png"),
                                          //   size: 16.h,
                                          //   color: AppColors.secondaryColor,
                                          // ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      allBlogsPostsController
                                      .blogsPostsListForPagination.length ==
                                  allBlogsPostsController.getAllBlogPostsModel
                                      .data!.data!.length &&
                              allBlogsPostsController.getAllBlogPostsModel.data!
                                      .meta!.currentPage !=
                                  allBlogsPostsController
                                      .getAllBlogPostsModel.data!.meta!.lastPage
                          ? Container(
                              margin: const EdgeInsets.fromLTRB(0, 0, 0, 18),
                              width: MediaQuery.of(context).size.width * .35,
                              child:
                                  generalController.getPaginationProgressCheck
                                      ? Container(
                                          height: generalController
                                                  .getPaginationProgressCheck
                                              ? 50.0
                                              : 0,
                                          color: Colors.transparent,
                                          child: const Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.primaryColor,
                                            ),
                                          ),
                                        )
                                      : ButtonWidgetOne(
                                          buttonText: 'Load More',
                                          onTap: () {
                                            allBlogsPostsController
                                                .paginationDataLoad(context);
                                          },
                                          buttonTextStyle:
                                              AppTextStyles.buttonTextStyle7,
                                          borderRadius: 5,
                                          buttonColor: AppColors.primaryColor,
                                        ))
                          : const SizedBox(),
                    ],
                  ),
                ),
        );
      });
    });
  }
}
