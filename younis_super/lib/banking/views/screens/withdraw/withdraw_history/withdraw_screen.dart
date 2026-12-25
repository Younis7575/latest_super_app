import 'package:flutter/material.dart';
import 'package:fuodz/banking/views/screens/withdraw/add_withdraw_screen/add_withdraw_method_screen.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/helper/date_converter.dart';
import 'package:fuodz/banking/core/helper/string_format_helper.dart';
import 'package:fuodz/banking/core/route/route.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_strings.dart';
import 'package:fuodz/banking/data/controller/withdraw/withdraw_history_controller.dart';
import 'package:fuodz/banking/data/repo/withdraw/withdraw_history_repo.dart';
import 'package:fuodz/banking/data/services/api_service.dart';
import 'package:fuodz/banking/views/components/custom_loader.dart';
import 'package:fuodz/banking/views/components/no_data/no_data_found_screen.dart';
import 'package:fuodz/banking/views/components/will_pop_widget.dart';
import 'package:fuodz/banking/views/screens/withdraw/widget/custom_withdraw_card.dart';
import 'package:fuodz/banking/views/screens/withdraw/widget/withdraw_bottom_sheet.dart';
import 'package:fuodz/banking/views/screens/withdraw/widget/withdraw_history_top.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({Key? key}) : super(key: key);

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  final ScrollController scrollController = ScrollController();

  void scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (Get.find<WithdrawHistoryController>().hasNext()) {
        Get.find<WithdrawHistoryController>().loadPaginationData();
      }
    }
  }

  @override
  void initState() {
    Get.put(ApiClient(sharedPreferences: Get.find()));
    Get.put(WithdrawHistoryRepo(apiClient: Get.find()));
    final controller =
        Get.put(WithdrawHistoryController(withdrawHistoryRepo: Get.find()));
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      controller.initData();
      scrollController.addListener(scrollListener);
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WithdrawHistoryController>(
      builder: (controller) => WillPopWidget(
        nextRoute: controller.isGoHome() ? RouteHelper.homeScreen : '',
        isOnlyBack: controller.isGoHome() ? false : true,
        child: SafeArea(
          child: Scaffold( 
            appBar: AppBar(
              title: Text(MyStrings.withdrawals.tr,
                  style: TextStyle(color: AppColor.shimmerBaseColor,)),
              backgroundColor:Theme.of(context).appBarTheme.backgroundColor,
              elevation: 0,
              leading: IconButton(
                onPressed: () {
                  String previousRoute = Get.previousRoute;
                  if (previousRoute == RouteHelper.menuScreen) {
                    Get.back();
                  } else {
                    Get.offAndToNamed(RouteHelper.homeScreen);
                  }
                },
                icon:   Icon(Icons.arrow_back,
                    color: AppColor.shimmerBaseColor, size: 20),
              ),
              actions: [
                GestureDetector(
                  onTap: () {
                    controller.changeSearchStatus();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(Dimensions.space7),
                    // decoration: const BoxDecoration(
                    //     color: MyColor.colorWhite, shape: BoxShape.circle),
                    child: Icon(
                        controller.isSearch ? Icons.clear : Icons.search,
                        color: AppColor.shimmerBaseColor,
                        size: 15),
                  ),
                ),
                const SizedBox(width: Dimensions.space7),
                GestureDetector(
                  onTap: () { 
                    Get.to(()=>AddWithdrawMethod());
                  },
                  child: Container(
                    margin: const EdgeInsets.only(
                        left: 7, right: 10, bottom: 7, top: 7),
                    padding: const EdgeInsets.all(Dimensions.space7),
                    // decoration: const BoxDecoration(
                    //     color: MyColor.colorWhite, shape: BoxShape.circle),
                    child:   Icon(Icons.add,
                        color: AppColor.shimmerBaseColor, size: 15),
                  ),
                ),
                const SizedBox(width: Dimensions.space15),
              ],
            ),
            body: controller.isLoading
                ? const CustomLoader()
                : Padding(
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
                              WithdrawHistoryTop(),
                              SizedBox(height: Dimensions.space10),
                            ],
                          ),
                        ),
                        Expanded(
                          child: controller.withdrawList.isEmpty &&
                                  controller.filterLoading == false
                              ? const Center(
                                  child: NoDataFoundScreen(),
                                )
                              : controller.filterLoading
                                  ? const CustomLoader()
                                  : SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height,
                                      child: ListView.separated(
                                        shrinkWrap: true,
                                        scrollDirection: Axis.vertical,
                                        physics: const BouncingScrollPhysics(),
                                        padding: EdgeInsets.zero,
                                        itemCount:
                                            controller.withdrawList.length + 1,
                                        controller: scrollController,
                                        separatorBuilder: (context, index) =>
                                            const SizedBox(
                                                height: Dimensions.space10),
                                        itemBuilder: (context, index) {
                                          if (index ==
                                              controller.withdrawList.length) {
                                            return controller.hasNext()
                                                ? const CustomLoader(
                                                    isPagination: true,
                                                  )
                                                : const SizedBox();
                                          }
                                          return CustomWithdrawCard(
                                            onPressed: () {
                                              WithdrawBottomSheet()
                                                  .withdrawBottomSheet(
                                                      index,
                                                      context,
                                                      controller.currency);
                                            },
                                            trxValue: controller
                                                    .withdrawList[index].trx ??
                                                "",
                                            date: DateConverter
                                                .isoToLocalDateAndTime(
                                                    controller
                                                            .withdrawList[index]
                                                            .createdAt ??
                                                        ""),
                                            status: controller.getStatus(index),
                                            statusBgColor:
                                                controller.getColor(index),
                                            amount:
                                                "${Converter.formatNumber(controller.withdrawList[index].finalAmount ?? " ")} ${controller.currency}",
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
