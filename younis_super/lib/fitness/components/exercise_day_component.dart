import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/models/day_exercise_response.dart';
import 'package:fuodz/fitness/screens/exercise_detail_screen.dart';
import 'package:fuodz/fitness/screens/subscribe_screen.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';
import 'package:fuodz/fitness/utils/app_common.dart';

class ExerciseDayComponent extends StatefulWidget {
  static String tag = '/ExerciseDayComponent';
  final DayExerciseModel? mDayExerciseModel;
  final List<String>? mSets;

  ExerciseDayComponent({this.mDayExerciseModel, this.mSets});

  @override
  ExerciseDayComponentState createState() => ExerciseDayComponentState();
}

class ExerciseDayComponentState extends State<ExerciseDayComponent> {
  @override
  Widget build(BuildContext context) {
    return Container(
      // decoration: appStore.isDarkMode ? boxDecorationWithRoundedCorners(borderRadius: radius(12)) : boxDecorationRoundedWithShadow(12),
      padding: EdgeInsets.fromLTRB(10, 10, 10, 8),
      margin: EdgeInsets.only(bottom: 8, top: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              cachedImage(widget.mDayExerciseModel!.exerciseImage.validate(), width: 55, height: 55, fit: BoxFit.fill).cornerRadiusWithClipRRect(10),
              12.width,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  6.height,
                  Text(widget.mDayExerciseModel!.exerciseTitle.validate(), style: boldTextStyle(), maxLines: 1, overflow: TextOverflow.ellipsis),
                  6.height,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (widget.mDayExerciseModel!.exercise!.type == DURATION) Text(widget.mDayExerciseModel!.exercise!.duration.toString() + " " + "Duration", style: secondaryTextStyle(size: 12)),
                      if (widget.mDayExerciseModel!.exercise!.type == SETS) Text(widget.mSets!.join(" ").toString(), style: secondaryTextStyle(size: 12)),
                      if (widget.mDayExerciseModel!.exercise!.isPremium == 1) mPro()
                    ],
                  ),
                ],
              ).expand()
            ],
          ).expand(),
        ],
      ),
    ).onTap(() {
      // widget.mDayExerciseModel!.exercise!.isPremium == 1
      //     ? userStore.isSubscribe == 0
      //         ? SubscribeScreen().launch(context)
      //         : ExerciseDetailScreen(mExerciseName: widget.mDayExerciseModel!.exerciseTitle.validate(), mExerciseId: widget.mDayExerciseModel!.exerciseId.validate()).launch(context)
          // : 
          ExerciseDetailScreen(mExerciseName: widget.mDayExerciseModel!.exerciseTitle.validate(), mExerciseId: widget.mDayExerciseModel!.exerciseId.validate()).launch(context);
    });
  }
}
