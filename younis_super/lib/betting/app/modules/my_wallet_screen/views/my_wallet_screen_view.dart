import 'package:date_time_format/date_time_format.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/custom_elevated_button.dart';
import 'package:get/get.dart';
import 'package:fuodz/betting/app/routes/app_pages.dart';
import '../../../../../constants/app_text_styles.dart';
import '../../../components/custom_loading_overlay.dart';
import '../../../components/my_widgets_animator.dart';
import '../controllers/my_wallet_screen_controller.dart';

class MyWalletScreenView extends GetView<MyWalletScreenController> {
  const MyWalletScreenView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MyWalletScreenController>(builder: (logic) {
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
                body: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: Get.width,
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () => Get.back(),
                              child: Icon(
                                Icons.arrow_back,
                                color: AppColor.shimmerBaseColor
                              ),
                            ),
                            Text(
                              'My Wallet',
                              style: AppTextStyle.head2TextStyle(context),
                            ),
                            Icon(
                              Icons.search,
                              color: AppColor.shimmerBaseColor,
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(20.0),
                        margin: const EdgeInsets.all(30.0),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              children: [
                                Text(
                                  'Deposit Balance',
                                  style: AppTextStyle.head2TextStyle(context),
                                ),
                                const SizedBox(
                                  height: 4.0,
                                ),
                                Text(
                                  '\$${logic.totalDeposit.value}',
                                  style: AppTextStyle.head3TextStyle(context),
                                )
                              ],
                            ),
                            Container(
                              width: 2.0,
                              height: 80.0,
                              color: Theme.of(context).primaryColor
                            ),
                            Column(
                              children: [
                                Text(
                                  'Current Balance',
                                  style: AppTextStyle.head3TextStyle(context),
                                ),
                                const SizedBox(
                                  height: 4.0,
                                ),
                                Text(
                                  '\$${logic.profile.user?.balance}',
                                  style: AppTextStyle.head3TextStyle(context),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                        child: Row(
                          children: [
                            Expanded(
                                child: SuperButton(
                      title: 'Deposit', 
                      onPressed: () { Get.toNamed(Routes.DEPOSIT_SCREEN); },
                      ), 
                            ),
                            const SizedBox(
                              width: 10.0,
                            ),
                            Expanded(
                                child: SuperButton(
                      title: 'Withdraw', 
                       onPressed: () => Get.toNamed(
                                  Routes.WITHDRAWAL_SCREEN,
                                  arguments: [logic.profile]),
                      ), 
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 20.0,
                      ),
                      Container(
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'All Transactions',
                              style: AppTextStyle.head2TextStyle(context),
                            ),
                          ],
                        ),
                      ),
                      ListView.builder(
                          itemCount:
                              logic.transactionLogModel.trans?.data?.length ??
                                  0,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemBuilder: (_, i) {
                            return Container(
                              padding: const EdgeInsets.all(4.0),
                              decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  radius: 25.0,
                                  backgroundColor: Theme.of(context).primaryColor,
                                  child: Transform.rotate(
                                      angle: 0.4,
                                      child: const Icon(Icons.arrow_forward)),
                                ),
                                title: Text(
                                  logic.transactionLogModel.trans?.data?[i]
                                          .description ??
                                      "",
                                  style: AppTextStyle.head3TextStyle(context),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'T. ID: ${logic.transactionLogModel.trans?.data?[i].trx}',
                                      style: AppTextStyle.head6TextStyle(context),
                                    ),
                                    Text(
                                      DateTimeFormat.format(
                                          DateTime.parse(logic
                                                  .transactionLogModel
                                                  .trans
                                                  ?.data?[i]
                                                  .createdAt ??
                                              ''),
                                          format:
                                              AmericanDateFormats.dayOfWeek),
                                      style: AppTextStyle.head3TextStyle(context),
                                    ),
                                  ],
                                ),
                                trailing: Text(
                                  '\$${logic.transactionLogModel.trans?.data?[i].amount}',
                                  style: AppTextStyle.head3TextStyle(context),
                                ),
                              ),
                            );
                          })
                    ],
                  ),
                ),
              ),
            );
          });
    });
  }
}
