import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'dart:ui';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/models/equipment_response.dart';
import 'package:fuodz/fitness/screens/exercise_list_screen.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:get/get.dart';

class EquipmentComponent extends StatelessWidget {
  final bool isGrid;
  final bool isSearch;
  final int? isEquId;
  final Function? onCall;
  final EquipmentModel mEquipmentModel;

  EquipmentComponent({
    required this.mEquipmentModel,
    this.isGrid = false,
    this.isSearch = false,
    this.isEquId,
    this.onCall,
  });

  @override
  Widget build(BuildContext context) {
    double width =  isGrid ? 190 : 185;
    double height = isGrid ? 190 : 185;

    return 
    CutCard(
      painter: SquareCard(),
      child:
      // children: [
        GestureDetector(
          onTap: () {
            if (isSearch) {
              // Toggle the selection state
              mEquipmentModel.isSelected = !mEquipmentModel.isSelected!;
              if (mEquipmentModel.isSelected!) {
                onCall?.call(mEquipmentModel.id);
              } else {
                onCall?.call(null);
              }
            } else {
              // Navigate to the exercise list screen
              Get.to(
                    () => ExerciseListScreen(
                  mTitle: mEquipmentModel.title.validate(),
                  isEquipment: true,
                  id: mEquipmentModel.id.validate(),
                ),
              );
            }
          },
          child: Column(
            // alignment: Alignment.bottomCenter,
            children: [
              _buildImageContainer(context, width, height),
              _buildBlurredTextOverlay(context, width),
            ],
          ),
        ),
    //   ],
    );
  }

  Widget _buildImageContainer(BuildContext context, double width, double height) {
    return cachedImage(
      mEquipmentModel.equipmentImage.validate(),
      width: 150,
      height: 150,
      fit: BoxFit.fill,
    ).cornerRadiusWithClipRRect(12);
  }

  Widget _buildBlurredTextOverlay(BuildContext context, double width) {
    return ClipRRect(
      borderRadius: radius(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          width: width,
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: boxDecorationWithRoundedCorners(
            backgroundColor: Colors.grey.shade100.withOpacity(0.5),
          ),
          child: Text(
            mEquipmentModel.title.validate(),
            style: boldTextStyle(color: Colors.black),
          ).center(),
        ),
      ),
    );
  }
}
