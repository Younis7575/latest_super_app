import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:date_time_format/date_time_format.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/custom_outline.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import '../../../components/custom_loading_overlay.dart';
import '../../../components/my_widgets_animator.dart';
import '../../home/controllers/home_controller.dart';
import '../../news_details_screen/bindings/news_details_binding.dart';
import '../../news_details_screen/views/news_details_screen_view.dart';
import '../controllers/news_screen_controller.dart';
import 'package:fuodz/client/views/pages/profile/gifpath.dart';

class NewsScreenView extends GetView<NewsScreenController> {
  const NewsScreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewsScreenController>(builder: (logic) {
      final homeLogic = Get.find<HomeController>();
      return MyWidgetsAnimator(
          apiCallStatus: logic.apiCallStatus,
          loadingWidget: () {
            return Scaffold(
              body: Center(child: getLoadingIndicator(msg: 'Loading Data')),
            );
          },
          errorWidget: () {
            return Scaffold(
              body: Center(child: getLoadingIndicator(msg: 'Please Try Again')),
            );
          },
          successWidget: () {
            return SafeArea(
              child: Scaffold(
                backgroundColor: PaintColor.bgColor,
                body:  
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          Container(
                            width: Get.width,
                            padding: const EdgeInsets.all(20.0),
                            decoration: BoxDecoration(
                              color: PaintColor.appBarColor,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () => homeLogic.currentIndex(0),
                                  child: Icon(Icons.arrow_back,
                                      color: AppColor.shimmerBaseColor),
                                ),
                                Text(
                                  'News',
                                  style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
                                ),
                                Image.asset(gifpath.search1,
                                    height: 24,
                                    width: 24,
                                    color: AppColor.shimmerBaseColor),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 2,
                                        mainAxisSpacing: 10.0,
                                        crossAxisSpacing: 10.0,
                                        childAspectRatio: 0.7),
                                itemCount: logic.data.news?.length ?? 0,
                                itemBuilder: (_, index) {
                                  return InkWell(
                                    onTap: () {
                                      Get.to(() => NewsDetailsScreenView(),
                                          binding: NewsDetailsScreenBinding(),
                                          arguments: [logic.data.news![index]]);
                                    },
                                    child:  CutCard(
                                      painter: SquareCard(),
                                      child: Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          children: [
                                            Container(
                                              height: 72.0,
                                              decoration: BoxDecoration(
                                                  image: DecorationImage(
                                                      image: NetworkImage(logic
                                                              .data
                                                              .news?[index]
                                                              .imageUrl ??
                                                          ''),
                                                      fit: BoxFit.fill)),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(4.0),
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.access_time_filled,
                                                    color: Theme.of(context)
                                                                .brightness ==
                                                            Brightness.dark
                                                        ? AppColor
                                                            .shimmerBaseColor
                                                        : Theme.of(context)
                                                            .primaryColor,
                                                  ),
                                                  const SizedBox(
                                                    width: 6.0,
                                                  ),
                                                  Text(
                                                    DateTimeFormat.format(
                                                        DateTime.parse(logic
                                                                .data
                                                                .news?[index]
                                                                .createdAt ??
                                                            ''),
                                                        format: 'D, M j'),
                                                   style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
                                                  )
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.all(4.0),
                                              child: Text(
                                                logic.data.news?[index].title ??
                                                    '',
                                                style: TextStyle(color: Theme.of(context).textTheme.bodyMedium!.color,),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                          )
                        ],
                      ),
                    ),
                  
              ),
            );
          });
    });
  }
}
