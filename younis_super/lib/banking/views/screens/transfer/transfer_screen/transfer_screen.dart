import 'package:flutter/material.dart';
import 'package:fuodz/banking/views/screens/transfer/my_bank_transfer_screen/my_bank_transfer_screen.dart';
import 'package:fuodz/banking/views/screens/transfer/other_bank_transfer_screen/transfer_other_bank_screen.dart';
import 'package:fuodz/banking/views/screens/transfer/transfer_history_screen/transfer_history_screen.dart';
import 'package:fuodz/banking/views/screens/transfer/wire_transfer_screen/wire_transfer_screen.dart';
import 'package:fuodz/constants/app_colors.dart';
import 'package:fuodz/constants/ui_data/ui_bg.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/route/route.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/my_strings.dart';
import 'package:fuodz/banking/data/controller/transfer/transfer_controller.dart';
import 'package:fuodz/banking/data/repo/transfer_repo/transfer_repo.dart';
import 'package:fuodz/banking/data/services/api_service.dart';
import 'package:fuodz/banking/views/components/buttons/rounded_button.dart';
import 'package:fuodz/banking/views/components/will_pop_widget.dart';
import 'widget/transfer_card.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({Key? key}) : super(key: key);

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  @override
  void initState() {
    Get.put(ApiClient(sharedPreferences: Get.find()));
    Get.put(TransferRepo(apiClient: Get.find()));
    final controller = Get.put(TransferController(repo: Get.find()));

    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      controller.checkWireTransferStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopWidget(
      nextRoute: RouteHelper.homeScreen,
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              MyStrings.transfer,
              style: TextStyle(color: AppColor.shimmerBaseColor, fontSize: 16),
            ),
            backgroundColor:Theme.of(context).appBarTheme.backgroundColor,
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          body: GetBuilder<TransferController>(
              builder: (controller) =>  
                  SingleChildScrollView(
                        padding: Dimensions.screenPaddingHV,
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: TransferCard(
                                      press: () {
                                        controller.changeIndex(1);
                                      },
                                      icon:
                                          Icons.transfer_within_a_station_outlined,
                                      title: MyStrings.transferWithinViserBank,
                                      isSelected: controller.selectedIndex == 1),
                                ),
                                const SizedBox(width: Dimensions.space15),
                                Expanded(
                                  child: TransferCard(
                                      press: () {
                                        controller.changeIndex(2);
                                      },
                                      icon: Icons.balance,
                                      title: MyStrings.otherBank,
                                      isSelected: controller.selectedIndex == 2),
                                ),
                              ],
                            ),
                            const SizedBox(height: Dimensions.space15),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                controller.isWireTransferEnable
                                    ? Expanded(
                                        child: TransferCard(
                                            press: () {
                                              controller.changeIndex(3);
                                            },
                                            icon: Icons.no_transfer_sharp,
                                            title: MyStrings.wireTransfer,
                                            isSelected:
                                                controller.selectedIndex == 3))
                                    : const SizedBox.shrink(),
                                controller.isWireTransferEnable
                                    ? const SizedBox(width: Dimensions.space15)
                                    : const SizedBox.shrink(),
                                Expanded(
                                  child: TransferCard(
                                      press: () {
                                        controller.changeIndex(4);
                                      },
                                      icon: Icons.history,
                                      title: MyStrings.transferHistory,
                                      isSelected: controller.selectedIndex == 4),
                                ),
                              ],
                            ),
                            SizedBox(
                                height: MediaQuery.of(context).size.height * .25),
                            RoundedButton(
                                press: () {
                                  if (controller.selectedIndex == 1) {
                                    Get.to(() => MyBankTransferScreen());
                                  } else if (controller.selectedIndex == 2) {
                                    // Get.toNamed(
                                    //     RouteHelper.otherBankTransferScreen);
                                    Get.to(() => TransferOtherBankScreen());
                                  } else if (controller.selectedIndex == 3) {
                                    // Get.toNamed(RouteHelper.wireTransferScreen);
                                    Get.to(() => WireTransferScreen());
                                  } else if (controller.selectedIndex == 4) {
                                    // Get.toNamed(RouteHelper.transferHistoryScreen);
                                    Get.to(() => TransferHistoryScreen());
                                  }
                                },
                                text: MyStrings.next),
                            const SizedBox(height: Dimensions.space30)
                          ],
                        ),
                      ),
                
              ),
        ),
      ),
    );
  }
}
