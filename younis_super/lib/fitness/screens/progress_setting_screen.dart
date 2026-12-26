import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/LiveStream.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/fitness_controller/ProgressSettingController.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/progress_setting_model.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:get/get.dart';

class ProgressSettingScreen extends StatelessWidget {
  static String tag = '/ProgressSetting';

  // Initialize the controller using GetX
  final ProgressSettingController controller = Get.put(ProgressSettingController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget( "MetricsSettings", context: context),
      body: Obx(() {
        return AnimatedListView(
          itemCount: controller.mProgressList.length,
          padding: EdgeInsets.all(16),
          shrinkWrap: true,
          itemBuilder: (context, index) {
            // Sorting the list before displaying
            controller.mProgressList.sort((a, b) => a.id!.compareTo(b.id!));
            ProgressSettingModel data = controller.mProgressList[index];
            return Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              margin: EdgeInsets.only(bottom: 16),
              decoration: boxDecorationWithRoundedCorners(
                  backgroundColor: data.isEnable == true
                      ? SuperLook.raised
                      : Get.isDarkMode
                      ? context.scaffoldBackgroundColor
                      : cardLightColor,
                  border: Border.all(
                    color: data.isEnable == true
                        ? primaryColor.withOpacity(0.80)
                        : GreyLightColor,
                  )),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${data.name.validate()}',
                        style: boldTextStyle(
                          color: data.isEnable == true
                              ? Colors.white
                              : Get.isDarkMode
                              ? Colors.white
                              : Colors.black,
                        ),
                      ),
                      data.isEnable == true
                          ? Image.asset(ic_radio_fill, height: 20, width: 20, color: Colors.white)
                          : Image.asset(ic_radio, color: primaryColor, height: 20, width: 20),
                    ],
                  ),
                  4.height,
                ],
              ).paddingSymmetric(vertical: 4).onTap(() async {
                // Toggle the progress setting
                ProgressSettingModel mSetting = ProgressSettingModel(
                  id: data.id,
                  name: data.name,
                  isEnable: !(data.isEnable ?? false), // Toggle the state
                );
                controller.updateProgress(mSetting);
                LiveStream().emit(PROGRESS_SETTING);
              }),
            );
          },
        );
      }),
    );
  }
}
