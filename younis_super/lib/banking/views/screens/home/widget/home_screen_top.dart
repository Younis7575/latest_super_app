import 'package:flutter/material.dart';
import 'package:fuodz/constants/app_text_styles.dart';
import 'package:get/get.dart';
import 'package:fuodz/banking/core/utils/dimensions.dart';
import 'package:fuodz/banking/core/utils/url.dart';
import 'package:fuodz/banking/data/controller/home/home_controller.dart';
import 'package:fuodz/banking/views/components/circle_widget/circle_image_button.dart';

import 'balance_animated_app_bar.dart';

class HomeScreenTop extends StatefulWidget {
  const HomeScreenTop({Key? key}) : super(key: key);

  @override
  State<HomeScreenTop> createState() => _HomeScreenTopState();
}

class _HomeScreenTopState extends State<HomeScreenTop> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<BankingHomeController>(
      builder: (controller) => Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 8,
                child: GestureDetector(
                  onTap: () {
                    // Get.toNamed(RouteHelper.profileScreen);
                  },
                  child: Row(
                    children: [
                      CircleImageWidget(
                        height: 40,
                        width: 40,
                        isProfile: true,
                        isAsset: false,
                        imagePath:
                            '${UrlContainer.domainUrl}/assets/images/user/profile/${controller.imagePath}',
                        press: () {
                          // Get.toNamed(RouteHelper.profileScreen);
                        },
                      ),
                      const SizedBox(width: Dimensions.space15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(controller.username,
                              textAlign: TextAlign.left,
                              style: AppTextStyle.head7TextStyle(context),
                                  ),
                          const SizedBox(height: Dimensions.space5),
                          Text(controller.accountNumber,
                              textAlign: TextAlign.left,
                             style: AppTextStyle.head7TextStyle(context),
                                  ),
                          const SizedBox(height: Dimensions.space5),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                width: 15,
              ),
              const Spacer(),
              SizedBox(
                  width: 130,
                  child: BalanceAnimationContainer(
                    amount: controller.balance,
                    curSymbol: controller.currencySymbol,
                  )),
            ],
          ),
        ],
      ),
    );
  
  
  }
}
