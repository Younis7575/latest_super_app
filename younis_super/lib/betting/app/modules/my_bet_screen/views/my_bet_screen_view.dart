import 'package:flutter/material.dart';
import 'package:fuodz/betting/app/modules/home/controllers/home_controller.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/payment_method/stripe_service.dart';
import 'package:get/get.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import '../../../../../widgets/states/search.empty.dart';
import '../../../../utils/my_bet_widget.dart';
import '../../../components/custom_loading_overlay.dart';
import '../../../components/my_widgets_animator.dart';
import '../controllers/my_bet_screen_controller.dart';

class MyBetScreenView extends GetView<MyBetScreenController> {
  const MyBetScreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MyBetScreenController>(builder: (logic) {
      // String type = "product";
      String type = "betting";
      final homeLogic = Get.find<HomeController>();
      // return MyWidgetsAnimator(
      //     apiCallStatus: logic.apiCallStatus,
      //     loadingWidget: () {
      //       return Scaffold(
      //         body: Center(child: getLoadingIndicator(msg: 'Loading Data')),
      //       );
      //     },
      //     errorWidget: () {
      //       return Scaffold(
      //         body: Center(child: getLoadingIndicator(msg: 'Please Try Again')),
      //       );
      //     },
      //     successWidget: () {
      return SmartRefresher(
        controller: logic.refreshController,
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: logic.loadBetsData,
        onLoading: () => logic.getBets(),
        child: DefaultTabController(
          length: 4,
          child: SafeArea(
            child: Scaffold(
              backgroundColor: PaintColor.bgColor,
              body: SingleChildScrollView(
                child:
                    // type == "betting"?EmptySearch(type: type):
                    Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    
                    // ),
                    Container(
                      width: Get.width,
                      padding: const EdgeInsets.all(20.0),
                      decoration:
                          BoxDecoration(color: Theme.of(context).primaryColor),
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
                            'My Bet',
                            style: TextStyle(
                                color: AppColor.shimmerBaseColor, fontSize: 18),
                          ),
                          Icon(Icons.search, color: AppColor.shimmerBaseColor),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 20.0,
                    ),
                    Material(
                      color: Theme.of(context).cardColor,
                      child: TabBar(
                          indicator: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          unselectedLabelColor: Theme.of(context).primaryColor,
                          tabs: const [
                            Tab(
                              text: 'All',
                            ),
                            Tab(
                              text: 'Pending',
                            ),
                            Tab(
                              text: 'Wins',
                            ),
                            Tab(
                              text: 'Loses',
                            ),
                          ]),
                    ),
                    const SizedBox(
                      height: 20.0,
                    ),
                    SizedBox(
                      height: Get.height / 1.45,
                      width: Get.width,
                      child: TabBarView(children: [
                        ListView.builder(
                            itemCount: logic.betLogModel.logs?.length ?? 0,
                            itemBuilder: (_, i) {
                              return MyBetWidget(
                                betLogModel: logic.betLogModel,
                                index: i,
                                visible: "3",
                              );
                            }),
                        ListView.builder(
                            itemCount: logic.betLogModel.logs?.length ?? 0,
                            itemBuilder: (_, i) {
                              return MyBetWidget(
                                betLogModel: logic.betLogModel,
                                index: i,
                                visible: "0",
                              );
                            }),
                        ListView.builder(
                            itemCount: logic.betLogModel.logs?.length ?? 0,
                            itemBuilder: (_, i) {
                              return MyBetWidget(
                                betLogModel: logic.betLogModel,
                                index: i,
                                visible: "1",
                              );
                            }),
                        ListView.builder(
                            itemCount: logic.betLogModel.logs?.length ?? 0,
                            itemBuilder: (_, i) {
                              return MyBetWidget(
                                betLogModel: logic.betLogModel,
                                index: i,
                                visible: "-1",
                              );
                            }),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      // });
    });
  }
}
