import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/constants/ui_data/custom_super_formfield.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/fitness_controller/diet_controller.dart';
import 'package:fuodz/fitness/screens/favourite_screen.dart';
import 'package:fuodz/fitness/components/featured_diet_component.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/screens/view_all_diet.dart';
import 'package:fuodz/fitness/components/diet_category_component.dart';
import 'package:fuodz/fitness/extensions/app_text_field.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/horizontal_list.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/models/diet_response.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'no_data_screen.dart';
import 'view_diet_category_screen.dart';
import 'package:get/get.dart';

class DietScreen extends StatelessWidget {
  final DietController controller = Get.put(DietController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: appBarWidget(
         "Diet",
        context: context,
        showBack: false,
        titleSpacing: 16,
        actions: [
          IconButton(
            icon: Image.asset(
              ic_favorite,
              height: 25,
              width: 25,
              color: primaryColor,
            ),
            onPressed: () {
              Get.to(FavouriteScreen(index: 1));
            },
          ).paddingSymmetric(horizontal: 16),
        ],
      ),
      body: Obx(() {
        return Stack(
          children: [
            SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CustomPaint(
                      painter: CustomSuperForm(),
                      child: AppTextField(
                        controller: controller.searchController,
                        textFieldType: TextFieldType.OTHER,
                        isValidationRequired: false,
                        autoFocus: false,
                        decoration: defaultInputDecoration(
                          context,
                          isFocusTExtField: true,
                          label:  "Search",
                        
                        ),
                        onChanged: (value) {
                          controller.searchText.value = value;
                          controller.getDietDataAPI();
                        },
                      ).paddingSymmetric(horizontal: 16),
                    ),
                  ),
                  controller.searchText.isEmpty
                      ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          8.height,
                          mHeading( "Diet Categories", onCall: () {
                            Get.to(ViewDietCategoryScreen());
                          }),
                          HorizontalList(
                            physics: BouncingScrollPhysics(),
                            itemCount: controller.dietCategoryList.length,
                            padding: EdgeInsets.only(left: 16, right: 8),
                            itemBuilder: (context, index) {
                              return DietCategoryComponent(
                                mCategoryDietModel: controller.dietCategoryList[index],
                              );
                            },
                          ),
                        ],
                      ).visible(controller.dietCategoryList.isNotEmpty),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          8.height,
                          mHeading( "Best Diet Discoveries", onCall: () {
                            Get.to(ViewAllDiet(isFeatured: true, mTitle:  "Best Diet Discoveries"))?.then((value) {
                              controller.getDietData();
                            });
                          }),
                          HorizontalList(
                            physics: BouncingScrollPhysics(),
                            itemCount: controller.featuredDietList.length,
                            padding: EdgeInsets.only(left: 16, right: 8, top: 4),
                            itemBuilder: (context, index) {
                              return FeaturedDietComponent(
                                mDietModel: controller.featuredDietList[index],
                              );
                            },
                          ),
                        ],
                      ).visible(controller.featuredDietList.isNotEmpty),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          mHeading( "Dietary Options", onCall: () {
                            Get.to(ViewAllDiet(mTitle:  "Dietary Options"))?.then((value) {
                              controller.getDietData();
                            });
                          }),
                          mDietSearchList(controller.otherDietList),
                        ],
                      ).visible(controller.otherDietList.isNotEmpty),
                    ],
                  )
                      : Stack(
                    children: [
                      mDietSearchList(controller.dietList).paddingTop(16),
                      SizedBox(
                        // height: context.height() * 0.6,
                        child: NoDataScreen(
                          mTitle:  "ResultNoFound",
                        ).visible(controller.dietList.isEmpty && !controller.isLoading.value),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Loader().visible(controller.isLoading.value),
          ],
        );
      }),
    );
  }

  Widget mHeading(String title, {bool isSeeAll = false, Function? onCall}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: boldTextStyle(size: 18)).paddingSymmetric(horizontal: 16),
        IconButton(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          onPressed: () {
            onCall?.call();
          },
          icon: Icon(Feather.chevron_right, color: primaryColor),
        ),
      ],
    );
  }

  Widget mDietSearchList(List<DietModel> list) {
    return ListView.builder(
      itemCount: list.length,
      padding: EdgeInsets.symmetric(horizontal: 16),
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return FeaturedDietComponent(
          isList: true,
          mDietModel: list[index],
        );
      },
    );
  }
}
