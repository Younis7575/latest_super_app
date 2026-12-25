import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/models/exercise_response.dart';
import 'package:fuodz/fitness/screens/exercise_detail_screen.dart';
import 'package:fuodz/fitness/screens/subscribe_screen.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';
import 'package:fuodz/fitness/utils/app_common.dart';

class ExerciseComponent extends StatefulWidget {
  final ExerciseModel? mExerciseModel;
  final Function? onCall;

  ExerciseComponent({this.mExerciseModel, this.onCall});

  @override
  _ExerciseComponentState createState() => _ExerciseComponentState();
}

class _ExerciseComponentState extends State<ExerciseComponent> {
  List<String>? mSets = [];

  @override
  void initState() {
    if (widget.mExerciseModel!.type == SETS) {
      if (widget.mExerciseModel!.sets != null) {
        widget.mExerciseModel!.sets!.forEach((element) {
          if (widget.mExerciseModel!.based.toString() == TIME) {
            mSets!.add(element.time.toString() + "s");
          } else {
            mSets!.add(element.reps.toString() + "x");
          }
          setState(() {});
        });
      }
    }
    super.initState();
  }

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
              cachedImage(widget.mExerciseModel!.exerciseImage.validate(),
                      width: 55, height: 55, fit: BoxFit.cover)
                  .cornerRadiusWithClipRRect(10),
              12.width,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  6.height,
                  Text(widget.mExerciseModel!.title.validate(),
                      style: boldTextStyle(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  6.height,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (widget.mExerciseModel!.type == DURATION)
                        Text(
                            widget.mExerciseModel!.duration.validate() +
                                " " +
                                "Duration",
                            style: secondaryTextStyle(size: 12)),
                      if (widget.mExerciseModel!.type == SETS)
                        Text(mSets!.join(" ").toString(),
                            style: secondaryTextStyle(size: 12)),
                      if (widget.mExerciseModel!.isPremium == 1) mPro()
                    ],
                  ),
                ],
              ).expand()
            ],
          ).expand(),
        ],
      ),
    ).onTap(() {
      widget.mExerciseModel!.isPremium == 1
          ? ExerciseDetailScreen(
                  mExerciseName: widget.mExerciseModel!.title.validate(),
                  mExerciseId: widget.mExerciseModel!.id.validate())
              .launch(context)
          : ExerciseDetailScreen(
                  mExerciseName: widget.mExerciseModel!.title.validate(),
                  mExerciseId: widget.mExerciseModel!.id.validate())
              .launch(context);
    });
  }
}
