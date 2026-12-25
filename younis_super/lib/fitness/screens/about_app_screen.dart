import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/fitness_controller/AboutAppController.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/screens/privacy_policy_screen.dart';
import 'package:fuodz/fitness/screens/terms_and_conditions_screen.dart';
import 'package:fuodz/fitness/extensions/shared_pref.dart';
import 'about_us_screen.dart';
import 'package:fuodz/fitness/utils/app_images.dart';

class AboutAppScreen extends StatelessWidget {
  static String tag = '/AboutAppScreenzz';

  final AboutAppController controller = Get.put(AboutAppController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget("About App", context: context),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Obx(() {
              return Visibility(
                visible: controller.isPrivacyPolicyAvailable.value,
                child: Column(
                  children: [
                    mOption(ic_rate_us, "Privacy Policy", () {
                      // Get.to(() => PrivacyPolicyScreen(), transition: Transition.fade);
                    }),
                    Divider(height: 0),
                  ],
                ),
              );
            }),
            Obx(() {
              return Visibility(
                visible: controller.isTermsAvailable.value,
                child: Column(
                  children: [
                    mOption(ic_terms, "Terms of Services", () {
                      // Get.to(() => TermsAndConditionScreen(), transition: Transition.fade);
                    }),
                    Divider(height: 0),
                  ],
                ),
              );
            }),
            mOption(ic_info, "About Us", () {
              // Get.to(() => AboutUsScreen(), transition: Transition.fade);
            }),
          ],
        ),
      ),
    );
  }

  Widget mOption(String icon, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 24.0),
        child: Row(
          children: [
            Image.asset(icon, width: 24, height: 24), // Assuming icon is an asset image
            SizedBox(width: 16),
            Expanded(child: Text(title, style: TextStyle(fontSize: 16))),
          ],
        ),
      ),
    );
  }
}
