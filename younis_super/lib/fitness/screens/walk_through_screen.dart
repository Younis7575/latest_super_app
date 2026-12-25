import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fuodz/fitness/extensions/app_button.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/fitness_controller/walk_through_controller.dart';
import 'package:fuodz/fitness/screens/sign_in_screen.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:fuodz/fitness/extensions/common.dart';
import 'package:fuodz/fitness/extensions/shared_pref.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/walk_through_model.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_config.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class WalkThroughScreen extends StatelessWidget {
  final PageController _pageController = PageController();
  final WalkThroughController controller = Get.put(WalkThroughController()); // Initialize the controller

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        // statusBarIconBrightness: appStore.isDarkMode ? Brightness.light : Brightness.dark,
        // systemNavigationBarIconBrightness: appStore.isDarkMode ? Brightness.light : Brightness.dark,
      ),
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              top: context.statusBarHeight + 30,
              left: 20,
              right: 20,
              child: Image.asset(ic_walk_shape,  fit: BoxFit.fill),
            ),
            Obx(() {
              return PageView(
                controller: _pageController,
                children: controller.walkList.map((e) {
                  return Column(
                    children: [
                      Image.asset(e.image!,  fit: BoxFit.fill),
                    ],
                  ).paddingTop(context.statusBarHeight + 30);
                }).toList(),
                onPageChanged: controller.setCurrentIndex, // Update current index on page change
              );
            }),
            Obx(() {
              return Positioned(
                top: context.statusBarHeight,
                right: 4,
                child: TextButton(
                  style: ButtonStyle(overlayColor: MaterialStateProperty.all(Colors.transparent)),
                  onPressed: () {
                    // setValue(IS_FIRST_TIME, true);
                    // SignInScreen().launch(context);
                  },
                  child: Text( "Skip", style: boldTextStyle(color: primaryColor)),
                ),
              ).visible(controller.currentIndex.value != 2); // Only show if not on the last page
            }),
            Positioned(
              right: 24,
              left: 24,
              bottom: 50,
              child: Obx(() {
                return Column(
                  children: [
                    Text(controller.walkList[controller.currentIndex.value].title.toString(), style: boldTextStyle(size: 22), textAlign: TextAlign.center),
                    16.height,
                    dotIndicator(controller.walkList, controller.currentIndex.value),
                    30.height,
                    AppButton(
                      text: controller.currentIndex.value == 2 ?  "GetStarted" :  "Next",
                      // width: context.width(),
                      color: primaryColor,
                      onTap: () {
                        if (controller.currentIndex.value >= 2) {
                          // setValue(IS_FIRST_TIME, true);
                          // SignInScreen().launch(context);
                        } else {
                          _pageController.nextPage(duration: Duration(seconds: 1), curve: Curves.linearToEaseOut);
                        }
                      },
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

