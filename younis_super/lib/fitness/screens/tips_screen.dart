import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/fitness_controller/tips_controller.dart';
import 'package:fuodz/fitness/screens/youtube_player_screen.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'chewie_screen.dart';
import 'package:get/get.dart';

class TipsScreen extends StatelessWidget {
  static String tag = '/TipsScreen';
  final String? mTips;
  final String? mExerciseImage;
  final String? mExerciseVideo;
  final String? mExerciseInstruction;
  final TipsController _controller = Get.put(TipsController());

  TipsScreen({
    this.mTips,
    this.mExerciseVideo,
    this.mExerciseImage,
    this.mExerciseInstruction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBarWidget( "TipsInst", context: context),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            mExerciseVideo!.validate().contains("https://youtu")
                ? AspectRatio(aspectRatio: 12 / 7, child: YoutubePlayerScreen(url: mExerciseVideo.validate(), img: mExerciseImage.validate()))
                : ChewieScreen(mExerciseVideo.validate(), mExerciseImage.validate()).center(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  margin: EdgeInsets.all(16),
                  decoration: boxDecorationWithRoundedCorners(
                    // backgroundColor: appStore.isDarkMode ? context.cardColor : primaryOpacity,
                  ),
                  child: Obx(() => Column(
                    children: [
                      Row(children: [
                        Icon(Icons.info_outline, color: primaryColor, size: 25),
                        10.width,
                        Text(
                           "Tips",
                          // style: primaryTextStyle(size: 18, color: appStore.isDarkMode ? white : textPrimaryColor),
                        ).expand(),
                        Icon(
                          _controller.select.value ? Icons.keyboard_arrow_down_sharp : Icons.keyboard_arrow_up,
                          color: primaryColor,
                          size: 30,
                        ),
                      ]),
                      8.height.visible(!_controller.select.value),
                      Container(
                        child: htmlWidget(
                          context,
                          mTips.validate(),
                          textPrimaryColor,
                          primaryTextStyle(
                              // color: appStore.isDarkMode ? white : textPrimaryColor
                          ),
                        ),
                      ).visible(!_controller.select.value),
                    ],
                  )),
                ).onTap(() {
                  _controller.toggleSelect(); // Call the toggle method from the controller
                }),
                16.height,
                Text(
                   "Instruction",
                  style: boldTextStyle(),
                ).paddingSymmetric(horizontal: 16).visible(!mExerciseInstruction.isEmptyOrNull),
                16.height,
                Container(
                  margin: EdgeInsetsDirectional.symmetric(horizontal: 16),
                  child: htmlWidget(
                    context,
                    mExerciseInstruction.validate(),
                    textPrimaryColorGlobal,
                    primaryTextStyle(),
                  ),
                  padding: EdgeInsets.only(right: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

