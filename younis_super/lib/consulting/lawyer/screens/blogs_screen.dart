import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/components/extension.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/consulting/lawyer/screens/blog_detail_screen.dart';
import 'package:fuodz/consulting/lawyer/controllers/all_blogs_controller.dart';
import 'package:fuodz/streaming/common/common_ui.dart';
import 'package:get/get.dart';
import '../../api_services/post_service.dart';
import '../../api_services/urls.dart'; 
import 'package:fuodz/consulting/user/controllers/general_controller.dart';

import '../repositories/all_blogs_repo.dart';
import '../../widgets/appbar_widget.dart';
import '../../widgets/button_widget.dart';

class BlogsScreen extends StatefulWidget {
  const BlogsScreen({super.key});

  @override
  State<BlogsScreen> createState() => BlogsScreenState();
}

class BlogsScreenState extends State<BlogsScreen> {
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
           backgroundColor: PaintColor.bgColor,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: AppBarWidget(
              leadingIcon: Icons.arrow_left,
              leadingOnTap: () {
                Get.back();
              },
              richTextSpan:   TextSpan(
                text: 'Blogs',
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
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
                        childAspectRatio: 0.58,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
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

                                // Get.toNamed(PageRoutes.blogDetailScreen);
                                //  Get.put(()=>AllBlogsController());
                                 Get.to(() =>  BlogDetailScreen());
                              },
                              child: CutCard(
                                painter: SquareCard(),
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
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
                                                width: 160.w,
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
                                         style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        // "Lawyer Name",
                                        "${allBlogsPostsController.blogsPostsListForPagination[index].lawyerName}",
                                        textAlign: TextAlign.start,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                         style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        // "25th March, 2023",
                                        "${allBlogsPostsController.blogsPostsListForPagination[index].createdAt?.split(",").first}",
                                        textAlign: TextAlign.start,
                                         style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color),
                                      ),
                                    ],
                                  ),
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
                                          child:   Center(
                                            child: CircularProgressIndicator(
                                              color: AppColor.primaryColor,
                                            ),
                                          ),
                                        )
                                      : ButtonWidgetOne(
                                          buttonText: 'Load More',
                                          onTap: () {
                                            allBlogsPostsController
                                                .paginationDataLoad(context);
                                          },
                                          buttonTextStyle:TextStyle(color: AppColor.shimmerBaseColor),
                                          borderRadius: 5,
                                          buttonColor: AppColor.primaryColor,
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
