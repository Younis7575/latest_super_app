import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/rectangle_card.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/models/level_response.dart';
import 'package:fuodz/fitness/screens/exercise_list_screen.dart';
import 'package:fuodz/fitness/utils/app_common.dart';

class LevelComponent extends StatefulWidget {
  final LevelModel? mLevelModel;

  LevelComponent({this.mLevelModel});

  @override
  _LevelComponentState createState() => _LevelComponentState();
}

class _LevelComponentState extends State<LevelComponent> {
  @override
  Widget build(BuildContext context) {
    double? mHeight = 160;
    return  Padding(
      padding: const EdgeInsets.all(8.0),
      child: CutCard(
        painter: RectangleCard(),
        child: Stack(
          alignment: Alignment.center,
          children: [
            cachedImage(widget.mLevelModel!.levelImage.validate(), height: mHeight, width: context.width(), fit: BoxFit.cover).cornerRadiusWithClipRRect(16),
            mBlackEffect(context.width(), mHeight),
            Positioned(
              bottom: 22,
              child: Text(widget.mLevelModel!.title.validate(), style: boldTextStyle(color: whiteColor, size: 22)).paddingSymmetric(horizontal: 16),
            )
          ],
        ).paddingBottom(16).onTap(() {
          ExerciseListScreen(mTitle: widget.mLevelModel!.title.validate(), isLevel: true, id: widget.mLevelModel!.id.validate()).launch(context);
        }),
      ),
    );
  }
}
