import 'package:flutter/material.dart';
import 'package:fuodz/banking/views/screens/deposits/new_deposit/new_deposit_screen.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/helper/date_converter.dart';
import 'package:fuodz/banking/core/helper/string_format_helper.dart';
import 'package:fuodz/banking/core/route/route.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';
import 'package:fuodz/banking/core/utils/my_strings.dart';
import 'package:fuodz/banking/data/controller/deposit/deposit_history_controller.dart';
import 'package:fuodz/banking/data/repo/deposit/deposit_repo.dart';
import 'package:fuodz/banking/data/services/api_service.dart';
import 'package:fuodz/banking/views/components/custom_loader.dart';
import 'package:fuodz/banking/views/components/no_data/no_data_found_screen.dart';
import 'package:fuodz/banking/views/components/will_pop_widget.dart';
import 'package:fuodz/banking/views/screens/deposits/widget/custom_deposits_card.dart';
import 'package:fuodz/banking/views/screens/deposits/widget/deposit_bottom_sheet.dart';
import 'package:fuodz/banking/views/screens/deposits/widget/deposit_history_top.dart';

class DepositsScreen extends StatefulWidget {
  const DepositsScreen({Key? key}) : super(key: key);

  @override
  State<DepositsScreen> createState() => _DepositsScreenState();
}

class _DepositsScreenState extends State<DepositsScreen> {
  final ScrollController scrollController = ScrollController();

  fetchData() {
    Get.find<DepositController>().fetchNewList();
  }

  void _scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (Get.find<DepositController>().hasNext()) {
        fetchData();
      }
    }
  }

  @override
  void initState() {
    Get.put(ApiClient(sharedPreferences: Get.find()));
    Get.put(DepositRepo(apiClient: Get.find()));
    final controller = Get.put(DepositController(depositRepo: Get.find()));
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      controller.beforeInitLoadData();
      scrollController.addListener(_scrollListener);
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DepositController>(
      builder: (controller) => WillPopWidget(
        nextRoute: controller.isGoHome() ? RouteHelper.homeScreen : '',
        isOnlyBack: controller.isGoHome() ? false : true,
        child: SafeArea(
          child: Scaffold(
            appBar: AppBar(
              title: Text(MyStrings.deposits,
                  style: TextStyle(
                    color: AppColor.shimmerBaseColor,
                  )),
              backgroundColor:Theme.of(context).appBarTheme.backgroundColor,
              elevation: 0,
              leading: IconButton(
                onPressed: () {
                  Get.back();
                  // String previousRoute = Get.previousRoute;
                  // if (previousRoute == RouteHelper.menuScreen ||
                  //     previousRoute == RouteHelper.notificationScreen) {
                  //   Get.back();
                  // } else {
                  //   Get.offAndToNamed(RouteHelper.homeScreen);
                  // }
                },
                icon: const Icon(Icons.arrow_back,
                    color: MyColor.colorWhite, size: 20),
              ),
              actions: [
                GestureDetector(
                  onTap: () {
                    controller.changeIsPress();
                  },
                  child: Container(
                      padding: const EdgeInsets.all(Dimensions.space7),
                      // decoration: const BoxDecoration(
                      //     color: MyColor.colorWhite, shape: BoxShape.circle
                      //     ),
                      child: Icon(
                          controller.isSearch ? Icons.clear : Icons.search,
                          color: AppColor.shimmerBaseColor,
                          size: 15)),
                ),
                const SizedBox(width: Dimensions.space7),
                GestureDetector(
                  onTap: () {
                    Get.to(() => NewDepositScreen());
                  },
                  child: Container(
                    margin: const EdgeInsets.only(
                        left: 7, right: 10, bottom: 7, top: 7),
                    padding: const EdgeInsets.all(Dimensions.space7),
                    // decoration: const BoxDecoration(
                    //     color: MyColor.colorWhite, shape: BoxShape.circle),
                    child: Icon(Icons.add,
                        color: AppColor.shimmerBaseColor, size: 15),
                  ),
                ),
              ],
            ),
            body: controller.isLoading
                ? const CustomLoader()
                :  
                      Padding(
                        padding: const EdgeInsets.only(
                            top: Dimensions.space20,
                            left: Dimensions.space15,
                            right: Dimensions.space15),
                        child: Column(
                          children: [
                            Visibility(
                              visible: controller.isSearch,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  DepositHistoryTop(),
                                  SizedBox(height: Dimensions.space15),
                                ],
                              ),
                            ),
                            Expanded(
                              child: controller.depositList.isEmpty &&
                                      controller.searchLoading == false
                                  ? NoDataFoundScreen(
                                      title: MyStrings.noDepositFound,
                                      height: controller.isSearch ? 0.75 : 0.8)
                                  : controller.searchLoading
                                      ? const Center(
                                          child: CustomLoader(),
                                        )
                                      : SizedBox(
                                          height: MediaQuery.of(context)
                                              .size
                                              .height,
                                          child: ListView.separated(
                                            shrinkWrap: true,
                                            controller: scrollController,
                                            scrollDirection: Axis.vertical,
                                            physics:
                                                const BouncingScrollPhysics(),
                                            padding: EdgeInsets.zero,
                                            itemCount:
                                                controller.depositList.length +
                                                    1,
                                            separatorBuilder: (context,
                                                    index) =>
                                                const SizedBox(
                                                    height: Dimensions.space10),
                                            itemBuilder: (context, index) {
                                              if (controller
                                                      .depositList.length ==
                                                  index) {
                                                return controller.hasNext()
                                                    ? SizedBox(
                                                        height: 40,
                                                        width: MediaQuery.of(
                                                                context)
                                                            .size
                                                            .width,
                                                        child: const Center(
                                                          child: CustomLoader(),
                                                        ),
                                                      )
                                                    : const SizedBox();
                                              }
                                              return CustomDepositsCard(
                                                onPressed: () {
                                                  DepositBottomSheet
                                                      .depositBottomSheet(
                                                          context, index);
                                                },
                                                trxValue: controller
                                                        .depositList[index]
                                                        .trx ??
                                                    "",
                                                date: DateConverter
                                                    .isoToLocalDateAndTime(
                                                        controller
                                                                .depositList[
                                                                    index]
                                                                .createdAt ??
                                                            ""),
                                                status:
                                                    controller.getStatus(index),
                                                statusBgColor: controller
                                                    .getStatusColor(index),
                                                amount:
                                                    "${Converter.formatNumber(controller.depositList[index].amount ?? " ")} ${controller.currency}",
                                              );
                                            },
                                          ),
                                        ),
                            ),
                          ],
                        ),
                      ),
                   
          ),
        ),
      ),
    );
  }
}
