import 'package:autoscale_tabbarview/autoscale_tabbarview.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/zocdoc/en.dart';
import 'package:get/get.dart';
import '../../../../utils/bet_card_widget.dart';
import '../controllers/dashboard_screen_controller.dart';

class DashboardScreenView extends GetView<DashboardScreenController> {
  const DashboardScreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardScreenController>(builder: (logic) {
      // return MyWidgetsAnimator(
      //     apiCallStatus: logic.apiCallStatus,
      //     loadingWidget: () {
      //       return Scaffold(
      //         body: Center(child: Text('Loading Data')),
      //       );
      //     },
      //     errorWidget: () {
      //       return Scaffold(
      //         body: Center(child: Text('Please try again')),
      //       );
      //     },
      //     successWidget: () {
      return SafeArea(
        child: DefaultTabController(
          length: 2,
          child: Scaffold(
             backgroundColor: PaintColor.bgColor,
            body: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: Get.width,
                    padding: const EdgeInsets.all(20.0),
                    decoration: BoxDecoration(
                      color:   PaintColor.appBarColor
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          child: Icon(
                            Icons.arrow_back,
                            color:
                                Theme.of(context).textTheme.bodyMedium!.color,
                          ),
                          onTap: () {
                            Get.back();
                          },
                        ),
                        Text(
                          logic.appName.value,
                          style: TextStyle(
                            color:
                                Theme.of(context).textTheme.bodyMedium!.color,
                          ),
                        ),
                        Icon(Icons.search, color: AppColor.shimmerBaseColor),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 200.0,
                        child: CarouselSlider(
                          options: CarouselOptions(
                            height: 150.0,
                            viewportFraction:
                                0.8, // Adjust the visible portion of each image
                            autoPlay: true, // Enable autoplay if desired
                            // Other customization options as needed
                          ),
                          items: logic.data.slider?.map((sliderItem) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 10.0),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.zero,
                                    child: Image.network(
                                      '${IMAGE}banner/${sliderItem.image}',
                                      width: Get.width /
                                          1.2, // Assuming you have 'Get' for responsive width
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                );
                              }).toList() ??
                              [],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                        child: Text(
                          'In Play',
                          style: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyLarge!.color),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Container(
                          color: Colors.transparent,
                          child: TabBar(
                            isScrollable: false,
                            labelStyle: TextStyle(
                              color:
                                  Theme.of(context).textTheme.bodyMedium!.color,
                            ),
                            indicator: BoxDecoration(
                              color: PaintColor.appBarColor,
                              border: Border.all(
                                  color: PaintColor.NeonOutline, width: 0.2),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            indicatorWeight: 2,
                            indicatorPadding: EdgeInsets.zero,
                            unselectedLabelColor:PaintColor.unselectedColor,
                            tabs: const [
                              Tab(
                                text: 'Live Now',
                              ),
                              Tab(
                                text: 'Upcoming',
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      AutoScaleTabBarView(
                          // Its height is measured only once, so it starts again when the matches arrive.
                          key: ValueKey('${logic.data.matches?.length}-${logic.data.upComMatche?.length}'),
                          children: [
                        ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: logic.data.matches?.length ?? 0,
                            itemBuilder: (_, i) {
                              return BetCardWidget(
                                matches: logic.data.matches![i],
                              );
                            }),
                        ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: logic.data.upComMatche?.length ?? 0,
                            itemBuilder: (_, i) {
                              return UpComingBetCardWidget(
                                matches: logic.data.upComMatche![i],
                              );
                            }),
                      ]),
                    ],
                  )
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
