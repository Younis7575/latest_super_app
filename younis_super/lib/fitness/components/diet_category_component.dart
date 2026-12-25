import 'package:fuodz/constants/ui_data/cut_card.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/square_card.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/models/category_diet_response.dart';
import 'package:fuodz/fitness/screens/view_all_diet.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/models/category_diet_response.dart';
import 'package:fuodz/fitness/screens/view_all_diet.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';

class DietCategoryComponent extends StatelessWidget {
  final CategoryDietModel? mCategoryDietModel;
  final bool isGrid;
  final VoidCallback? onCall; // Add onCall parameter

  DietCategoryComponent({
    this.mCategoryDietModel,
    this.isGrid = false,
    this.onCall, // Initialize onCall
  });

  @override
  Widget build(BuildContext context) {
    return CutCard(
      painter: SquareCard(),
      child: GestureDetector(
        onTap: () { 
          if (onCall != null) {
            onCall!();
          } else {
            ViewAllDiet(
              isCategory: true,
              mCategoryId: mCategoryDietModel!.id,
              mTitle: mCategoryDietModel!.title,
            ).launch(context);
          }
        },
        child: Container(
          // width: isGrid ? (context.width() - 48) / 2 : context.width() * 0.38,
          decoration: boxDecorationWithRoundedCorners(
            borderRadius: radius(12),  
          ),
          margin: EdgeInsets.only(top: 8),
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              cachedImage(
                mCategoryDietModel!.categorydietImage!.validate(),
                fit: BoxFit.contain,
                // width: context.width(),
                height: 100,
              ).cornerRadiusWithClipRRectOnly(topRight: 12, topLeft: 12),
              SizedBox(height: 4),
              Text(
                mCategoryDietModel!.title!.validate(),
                style: primaryTextStyle(size: 14),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ).paddingSymmetric(horizontal: 16),
              SizedBox(height: 16),
            ],
          ),
        ).paddingOnly(bottom: 8, right: isGrid ? 0 : 10),
      ),
    );
  }
}

