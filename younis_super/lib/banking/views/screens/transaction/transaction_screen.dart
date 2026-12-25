import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/helper/date_converter.dart';
import 'package:fuodz/banking/core/helper/string_format_helper.dart';
import 'package:fuodz/banking/core/route/route.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_color.dart';
import 'package:fuodz/banking/core/utils/my_strings.dart';
import 'package:fuodz/banking/core/utils/util.dart';
import 'package:fuodz/banking/data/controller/transaction/transaction_controller.dart';
import 'package:fuodz/banking/data/repo/account/transaction_log_repo.dart';
import 'package:fuodz/banking/data/services/api_service.dart';
import 'package:fuodz/banking/views/components/custom_loader.dart';
import 'package:fuodz/banking/views/components/no_data/no_data_found_screen.dart';
import 'package:fuodz/banking/views/components/text/label_text.dart';
import 'package:fuodz/banking/views/components/will_pop_widget.dart';
import 'package:fuodz/banking/views/screens/transaction/widget/bottom_sheet.dart';
import 'package:fuodz/banking/views/screens/transaction/widget/custom_transaction_card.dart';
import 'package:fuodz/banking/views/screens/transaction/widget/filter_row_widget.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({Key? key}) : super(key: key);

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final ScrollController scrollController = ScrollController();

  fetchData() {
    Get.find<TransactionController>().loadTransaction();
  }

  void scrollListener() {
    if (scrollController.position.pixels ==
        scrollController.position.maxScrollExtent) {
      if (Get.find<TransactionController>().hasNext()) {
        fetchData();
      }
    }
  }

  @override
  void initState() {
    Get.put(ApiClient(sharedPreferences: Get.find()));
    Get.put(TransactionRepo(apiClient: Get.find()));
    final controller =
        Get.put(TransactionController(transactionRepo: Get.find()));

    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      controller.initialSelectedValue();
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
    return WillPopWidget(
      nextRoute: RouteHelper.homeScreen,
      child: SafeArea(
        child: GetBuilder<TransactionController>(
          builder: (controller) => Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
              elevation: 0,
              centerTitle: true,
              leading: const SizedBox(),
              title: Text(MyStrings.transaction.tr,
                  style: TextStyle(color: AppColor.shimmerBaseColor)),
              actions: [
                Padding(
                  padding:
                      const EdgeInsetsDirectional.only(end: Dimensions.space15),
                  child: GestureDetector(
                    onTap: () {
                      controller.changeSearchIcon();
                    },
                    child: controller.isSearch
                        ? const Icon(Icons.clear,
                            // color: MyColor.primaryColor,
                            size: 15)
                        : Icon(Icons.menu),
                  ),
                )
              ],
            ),
            body: controller.isLoading
                ? const CustomLoader()
                : Padding(
                    padding: Dimensions.screenPaddingHV,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Visibility(
                          visible: controller.isSearch,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                vertical: 15, horizontal: 13),
                            margin: const EdgeInsets.only(
                                bottom: Dimensions.cardMargin),
                            decoration: BoxDecoration(
                                color: MyColor.getCardBg(),
                                borderRadius: BorderRadius.circular(
                                    Dimensions.defaultRadius),
                                boxShadow: MyUtil.getBottomSheetShadow()),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const LabelText(text: MyStrings.type),
                                          const SizedBox(
                                              height: Dimensions.space10),
                                          SizedBox(
                                            height: 40,
                                            child: FilterRowWidget(
                                                fromTrx: true,
                                                bgColor: Colors.transparent,
                                                text: controller
                                                        .selectedTrxType.isEmpty
                                                    ? MyStrings.trxType
                                                    : controller
                                                        .selectedTrxType,
                                                press: () {
                                                  showTrxBottomSheet(
                                                      controller
                                                          .transactionTypeList,
                                                      1,
                                                      MyStrings.selectTrxType,
                                                      context: context);
                                                }),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: Dimensions.space15),
                                    Expanded(
                                      flex: 3,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const LabelText(
                                              text: MyStrings.remark),
                                          const SizedBox(
                                              height: Dimensions.space10),
                                          SizedBox(
                                            height: 40,
                                            child: FilterRowWidget(
                                                fromTrx: true,
                                                bgColor: Colors.transparent,
                                                text: Converter
                                                    .replaceUnderscoreWithSpace(
                                                        controller
                                                                .selectedRemark
                                                                .isEmpty
                                                            ? MyStrings.any
                                                            : controller
                                                                .selectedRemark),
                                                press: () {
                                                  showTrxBottomSheet(
                                                      controller.remarksList
                                                          .map((e) => e.remark
                                                              .toString())
                                                          .toList(),
                                                      2,
                                                      MyStrings.selectRemarks,
                                                      context: context);
                                                }),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                                const SizedBox(height: Dimensions.space15),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const LabelText(
                                              text: MyStrings.trxNo),
                                          const SizedBox(
                                              height: Dimensions.space10),
                                          SizedBox(
                                            height: 45,
                                            width: MediaQuery.of(context)
                                                .size
                                                .width,
                                            child: CustomPaint(
                                              painter: CustomSuperForm(),
                                              child: TextFormField(
                                                cursorColor:  Theme.of(context)
                                                            .textTheme
                                                            .bodyMedium!
                                                            .color,
                                                style: TextStyle(
                                                        color: Theme.of(context)
                                                            .textTheme
                                                            .bodyMedium!
                                                            .color),
                                                keyboardType:
                                                    TextInputType.text,
                                                controller:
                                                    controller.trxController,
                                                decoration: InputDecoration(
                                                    hintText: '',
                                                    contentPadding:
                                                        const EdgeInsets.symmetric(
                                                            vertical: 15,
                                                            horizontal: 15),
                                                    hintStyle: TextStyle(
                                                        color: Theme.of(context)
                                                            .textTheme
                                                            .bodyMedium!
                                                            .color),
                                                    filled: true,
                                                    fillColor: MyColor
                                                        .transparentColor,
                                                    border: InputBorder.none,)
                                            
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: Dimensions.space10),
                                    InkWell(
                                      onTap: () {
                                        controller.filterData();
                                      },
                                      child: Container(
                                        height: 45,
                                        width: 45,
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.zero,
                                          color: AppColor.primaryColor,
                                        ),
                                        child:   Icon(Icons.search_outlined,
                                            color: AppColor.primaryColor,
                                            size: 18),
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                            child: controller.transactionList.isEmpty &&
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
                                          controller: scrollController,
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          shrinkWrap: true,
                                          padding: EdgeInsets.zero,
                                          scrollDirection: Axis.vertical,
                                          itemCount: controller
                                                  .transactionList.length +
                                              1,
                                          separatorBuilder: (context, index) =>
                                              const SizedBox(
                                                  height: Dimensions.space10),
                                          itemBuilder: (context, index) {
                                            if (controller
                                                    .transactionList.length ==
                                                index) {
                                              return controller.hasNext()
                                                  ? Container(
                                                      height: 40,
                                                      width:
                                                          MediaQuery.of(context)
                                                              .size
                                                              .width,
                                                      margin:
                                                          const EdgeInsets.all(
                                                              5),
                                                      child:
                                                          const CustomLoader())
                                                  : const SizedBox();
                                            }
                                            return GestureDetector(
                                              onTap: () {
                                                controller
                                                    .changeExpandIndex(index);
                                              },
                                              child: CustomTransactionCard(
                                                  index: index,
                                                  expandIndex: controller
                                                      .expandIndex,
                                                  trxType: controller
                                                          .transactionList[
                                                              index]
                                                          .trxType ??
                                                      '',
                                                  detailsText: controller
                                                          .transactionList[
                                                              index]
                                                          .details ??
                                                      "",
                                                  trxData:
                                                      controller.transactionList[index].trx ??
                                                          "",
                                                  dateData: DateConverter
                                                      .isoToLocalDateAndTime(
                                                          controller
                                                                  .transactionList[
                                                                      index]
                                                                  .createdAt ??
                                                              ""),
                                                  amountData:
                                                      "${controller.transactionList[index].trxType} ${Converter.formatNumber(controller.transactionList[index].amount.toString())} ${controller.transactionList[index].currency ?? ''}",
                                                  postBalanceData:
                                                      "${Converter.formatNumber(controller.transactionList[index].postBalance.toString())} ${controller.transactionList[index].currency ?? ''}"),
                                            );
                                          },
                                        ),
                                      ))
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
