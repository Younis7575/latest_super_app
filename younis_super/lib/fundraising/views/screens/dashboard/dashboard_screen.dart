import 'package:fuodz/constants/api.dart';
import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
import 'package:fuodz/fundraising/controller/dashboard/dashbaord_controller.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fundraising/views/screens/drawer/campaigns/campaign_details_screen.dart';
import 'package:get/get.dart';
import '../../../utils/strings.dart';
import '../../../widgets/dashboard/donate_card_widget.dart';
import '../../../widgets/others/svg_icon.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';

class FundraisingDashboardScreen extends StatefulWidget {
  FundraisingDashboardScreen({Key? key}) : super(key: key);

  @override
  State<FundraisingDashboardScreen> createState() =>
      _FundraisingDashboardScreenState();
}

class _FundraisingDashboardScreenState
    extends State<FundraisingDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
        body: GetBuilder<FundraisingDashboardController>(
            init: FundraisingDashboardController(),
            builder: (controller) {
              return controller.isLoading
                  ? CustomLoadingAPI()
                  : RefreshIndicator(
                      color: PaintColor.PaintNeon,
                      strokeWidth: 2.5,
                      onRefresh: () async {
                        controller.getDashboard();

                        return Future<void>.delayed(const Duration(seconds: 3));
                      },
                      child: ListView.builder(
                          itemCount:
                              controller.dashbaordModel.campaigns!.data.length,
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (BuildContext context, int index) {
                            return DonateCardWidget(
                              onPressed: () {
                                controller.id.value = controller
                                    .dashbaordModel.campaigns!.data[index].id
                                    .toString();
                                Get.to(() => CampaignsDetailsScreen());

                                // printInfo(info: controller.id.value);
                              },
                              tag: Strings.life.tr,
                              title: controller
                                  .dashbaordModel.campaigns!.data[index].title,
                              subTitle: (controller.dashbaordModel.campaigns!
                                              .data[index].desc)
                                          .length >
                                      60
                                  ? controller.dashbaordModel.campaigns!
                                      .data[index].desc
                                      .substring(0, 60) + "…"
                                  : controller.dashbaordModel.campaigns!
                                      .data[index].desc,
                              goal: double.parse(controller.dashbaordModel
                                  .campaigns!.data[index].ourGoal),
                              raised: double.parse(
                                controller.dashbaordModel.campaigns!.data[index]
                                    .raised,
                              ),
                              img:
                                  "${Api.baseUrl}/../${controller.dashbaordModel.campaigns!.data[index].image}",
                            );

                            // _homelessPeopleWidget(context),
                            // WhatPeopleSay(review: true),
                          }),
                    );
            }),

        // drawer: CustomDrawer(),
        appBar: _appBarWidget(context));
  }

  _appBarWidget(BuildContext context) {
    return AppBar(
      backgroundColor: PaintColor.appBarColor,
      leading: Builder(builder: (BuildContext context) {
        return IconButton(
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
            icon: SvgIcon(
              asset: 'assets/icon/menu.svg',
              height: 13,
              width: 17,
            ));
      }),
      title: Text(
        Strings.dashboard,
        style: TextStyle(
            color: Theme.of(context).textTheme.bodyMedium!.color, fontSize: 18),
      ),
      elevation: 0,
      centerTitle: true, 
    );
  }
}
