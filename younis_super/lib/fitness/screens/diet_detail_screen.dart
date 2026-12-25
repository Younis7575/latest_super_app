import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/fitness_controller/diet_detail_controller.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/models/diet_response.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/system_utils.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_config.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:get/get.dart';

class DietDetailScreen extends StatelessWidget {
  final DietModel? dietModel;
  final Function? onCall;
  final bool? isCategory;
  final bool? isFeatured;

  DietDetailScreen({
    this.dietModel,
    this.onCall,
    this.isFeatured,
    this.isCategory,
  });

  final DietDetailController controller = Get.put(DietDetailController());

  /// 0 = ingredients, 1 = instruction
  final RxInt tab = 0.obs;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.black45,
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      cachedImage(dietModel!.dietImage.validate(),
                          fit: BoxFit.cover, width: MediaQuery.of(context).size.width, height: 340),
                      Container(color: Colors.black45, width: MediaQuery.of(context).size.width, height: 340),
                    ],
                  ),
                  // Positioned(
                  //   top: context.statusBarHeight,
                  //   left: 0,
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       IconButton(
                  //         onPressed: () {
                  //           finish(context);
                  //         },
                  //         icon: Icon(appStore.selectedLanguageCode == 'ar' ? MaterialIcons.arrow_forward_ios : Octicons.chevron_left, color: whiteColor),
                  //       ),
                  //       if (dietModel!.isPremium == 1) mPro().paddingOnly(left: 16, top: 8),
                  //     ],
                  //   ),
                  // ),
                  Positioned(
                    top: context.statusBarHeight + 10,
                    left: 16,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Positioned(
                    top: context.statusBarHeight + 10,
                    right: 16,
                    child: GestureDetector(
                      onTap: () {
                        // Call the setDiet method from the controller
                        controller.setDiet(dietModel!.id.validate());
                        dietModel!.isFavourite = dietModel!.isFavourite == 1 ? 0 : 1;
                      },
                      child: Container(
                        padding: EdgeInsets.all(5),
                        decoration: boxDecorationWithRoundedCorners(
                            boxShape: BoxShape.circle,
                            backgroundColor: Colors.white.withOpacity(0.5)),
                        child: Obx(() => Image.asset(
                          controller.isFavorite.value >= 0 && dietModel!.isFavourite == 1
                              ? ic_favorite_fill
                              : ic_favorite,
                          height: 20,
                          width: 20,
                          color: dietModel!.isFavourite == 1
                              ? primaryColor
                              : Colors.white,
                        )),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 40,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dietModel!.title.validate(),
                          style: boldTextStyle(color: Colors.white, size: 20),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ).expand(),
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          margin: EdgeInsets.only(left: 16),
                          decoration: boxDecorationWithRoundedCorners(
                            borderRadius: radius(8),
                          ),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                WidgetSpan(
                                    child: Icon(Feather.clock,
                                            color: Colors.white, size: 16)
                                        .paddingRight(4)),
                                TextSpan(
                                    text: dietModel!.totalTime.validate(),
                                    style: secondaryTextStyle(
                                        color: Colors.white)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.65,
              minChildSize: 0.65,
              maxChildSize: 0.9,
              builder: (context, controller) => Container(
                decoration: boxDecorationWithRoundedCorners(
                    borderRadius: radiusOnly(topLeft: 20, topRight: 20),
                    backgroundColor: Color(0xFF212122)),
                child: SingleChildScrollView(
                  controller: controller,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 8),
                      Row(
                        children: [
                          getVitamins(
                                  ic_calories,
                                  dietModel!.calories.validate() + " " + "Kcal",
                                  "Calories")
                              .expand(),
                          dividerHorizontalLine(),
                          getVitamins(
                                  ic_carbs,
                                  dietModel!.carbs.validate() + " ${"G"}",
                                  "Carbs")
                              .expand(),
                          dividerHorizontalLine(),
                          getVitamins(ic_fat,
                                  dietModel!.fat.validate() + " ${"G"}", "Fat")
                              .expand(),
                          dividerHorizontalLine(),
                          getVitamins(
                                  ic_protein,
                                  dietModel!.protein.validate() + " ${"G"}",
                                  "Protein")
                              .expand(),
                        ],
                      ).paddingSymmetric(horizontal: 10, vertical: 8),
                      SizedBox(height: 8),
                      Divider(indent: 16, endIndent: 16, height: 0.5),
                      SizedBox(height: 8),
                      Container(
                        padding: EdgeInsets.only(top: 22),
                        decoration: BoxDecoration(
                            border: Border(bottom: BorderSide(width: 0.5))),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => tab.value = 0,
                              child: Obx(() => Container(
                                padding: EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                    border: Border(
                                        bottom: BorderSide(
                                            width: 1.5, color: tab.value == 0 ? primaryColor : Colors.transparent))),
                                child: Text("Ingredients",
                                        style:
                                            boldTextStyle(color: primaryColor))
                                    .center(),
                              )),
                            ).expand(),
                            GestureDetector(
                              onTap: () => tab.value = 1,
                              child: Obx(() => Container(
                                padding: EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                    border: Border(
                                        bottom: BorderSide(
                                            width: 1.5,
                                            color: tab.value == 1 ? primaryColor : Colors.transparent))),
                                child: Text("Instruction",
                                        style:
                                            boldTextStyle(color: primaryColor))
                                    .center(),
                              )),
                            ).expand(),
                          ],
                        ).paddingSymmetric(horizontal: 16),
                      ),
                      SizedBox(height: 16),
                      Obx(() => ingredients(context)), // Replace this with your logic to show ingredients or instructions
                    ],
                  ).paddingOnly(bottom: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Define the getVitamins method
  Widget getVitamins(String image, String title, String subTitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(image,
            height: 26, width: 26, fit: BoxFit.contain, color: primaryColor),
        SizedBox(height: 8),
        Text(title, style: boldTextStyle(color: Colors.white), textAlign: TextAlign.center),
        SizedBox(height: 4),
        Text(subTitle, style: secondaryTextStyle(color: Colors.white70)),
      ],
    );
  }

  // Define the dividerHorizontalLine method
  Widget dividerHorizontalLine() {
    return SizedBox(
      height: 65,
      child:
          VerticalDivider(width: 10, thickness: 1, indent: 10, endIndent: 10),
    );
  }

// Define your ingredients and instruction methods to accept BuildContext
  Widget ingredients(BuildContext context) {
    return Container(
      child: htmlWidget(
          context,
          (tab.value == 0 ? dietModel?.ingredients : dietModel?.description) ?? '', // Use null-aware operator
          Colors.white,
          primaryTextStyle(color: Colors.white)),
    ).paddingSymmetric(horizontal: 16);
  }

  Widget instruction(BuildContext context) {
    return Container(
      child: htmlWidget(
          context,
          dietModel?.isFeatured.toString() ?? '', // Use null-aware operator
          textPrimaryColorGlobal,
          primaryTextStyle()),
    ).paddingSymmetric(horizontal: 16);
  }
}
