import 'package:autoscale_tabbarview/autoscale_tabbarview.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import '../../../../utils/bet_card_widget.dart';
import '../../../components/custom_loading_overlay.dart';
import '../../../components/my_widgets_animator.dart';
import '../controllers/catedetails_controller.dart';

class CategoryDetailsScreenView
    extends GetView<CategoryDetailsScreenController> {
  CategoryDetailsScreenView({Key? key}) : super(key: key);
  final logic = Get.find<CategoryDetailsScreenController>();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CategoryDetailsScreenController>(builder: (logic) {
      // return 
      // MyWidgetsAnimator(
      //     apiCallStatus: logic.apiCallStatus,
      //     loadingWidget: () {
      //       return Scaffold(
      //         body: Center(child: Text('Loading Data')),
      //       );
      //     },
      //     errorWidget: () {
      //       return Scaffold(
      //         body: Center(child: Text('Please Try Again')),
      //       );
      //     },
      //     successWidget: () {
            return DefaultTabController(
              length: 2,
              child: SafeArea(
                child: Scaffold(
                   backgroundColor: PaintColor.bgColor,
                  body: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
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
                                onTap: () => Get.back(),
                                child: Icon(Icons.arrow_back,
                                    color: AppColor.shimmerBaseColor),
                              ),
                              Text(
                                'Matches',
                                style: TextStyle(
                                  color: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .color,
                                ),
                              ),
                              Icon(Icons.search,
                                  color: AppColor.shimmerBaseColor),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Container(
                            color: Colors.transparent,
                            child: TabBar(
                                isScrollable: false,
                                indicator: BoxDecoration(
                                  color: PaintColor.appBarColor,
                                  border: Border.all(
                                      color: AppColor.primaryColor, width: 0.2),
                                ),
                                indicatorSize: TabBarIndicatorSize.tab,
                                indicatorWeight: 2,
                                indicatorPadding: EdgeInsets.zero,
                                labelStyle: TextStyle(
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyMedium!
                                        .color),
                                unselectedLabelColor:PaintColor.unselectedColor,
                                tabs: const [
                                  Tab(
                                    text: 'Live Now',
                                  ),
                                  Tab(
                                    text: 'Upcoming',
                                  ),
                                ]),
                          ),
                        ),
                        const SizedBox(
                          height: 20.0,
                        ),
                        AutoScaleTabBarView(
                          // Its height is measured only once, so it starts again when the matches arrive.
                          key: ValueKey('${logic.data.matches?.length}'),
                          children: [
                          ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: logic.data.matches?.length ?? 0,
                              itemBuilder: (_, i) {
                                return CategoryBetCardWidget(
                                  matches: logic.data.matches![i],
                                  isVisible:
                                      logic.data.matches![i].status == "0"
                                          ? true
                                          : false,
                                );
                              }),
                          ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: logic.data.matches?.length ?? 0,
                              itemBuilder: (_, i) {
                                return CategoryBetCardWidget(
                                  matches: logic.data.matches![i],
                                  isVisible:
                                      logic.data.matches![i].status == "1"
                                          ? true
                                          : false,
                                );
                              }),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            );
          // });
    });
  }
}
