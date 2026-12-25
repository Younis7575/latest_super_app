import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/components/level_component.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/fitness_controller/home_controller.dart';
import 'package:fuodz/fitness/screens/view_body_part_screen.dart';
import 'package:fuodz/fitness/screens/view_equipment_screen.dart';
import 'package:fuodz/fitness/screens/view_level_screen.dart';
import 'package:fuodz/fitness/components/body_part_component.dart';
import 'package:fuodz/fitness/components/equipment_component.dart';
import 'package:fuodz/fitness/components/workout_component.dart';
import 'package:fuodz/fitness/extensions/app_text_field.dart';
import 'package:fuodz/fitness/extensions/common.dart';
import 'package:fuodz/fitness/extensions/horizontal_list.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/models/dashboard_response.dart';
import 'package:fuodz/fitness/screens/search_screen.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'filter_workout_screen.dart';
import 'notification_screen.dart';
import 'package:get/get.dart';

class HomeScreen extends StatelessWidget {
  final FitnessHomeController controller = Get.put(FitnessHomeController()); 
  final TextEditingController mSearchCont = TextEditingController();  
  final ScrollController mScrollController = ScrollController();  
  bool _showClearButton = false; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PaintColor.bgColor,
      appBar: PreferredSize( 
      
      
        preferredSize: Size.fromHeight(  70),
      
        child: Container(
          color: PaintColor.appBarColor,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Obx(() {
                  //   return Container(
                  //     decoration: boxDecorationWithRoundedCorners(boxShape: BoxShape.circle, border: Border.all(color: primaryColor, width: 1)),
                  //     child: cachedImage(userStore.profileImage.validate(), width: 42, height: 42, fit: BoxFit.cover).cornerRadiusWithClipRRect(100).paddingAll(1),
                  //   ).onTap(() {
                  //     EditProfileScreen().launch(context);
                  //   });
                  // }),
                  10.width,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Home",
                        style: boldTextStyle(size: 18),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                      // appStore.selectedLanguageCode == 'ar ' ? 0.height : 2.height,
                      // Text( "lblHomeWelMsg", style: secondaryTextStyle()),
                    ],
                  ).expand(),
                ],
              ).expand(),
              Container(
                decoration: boxDecorationWithRoundedCorners(
                  borderRadius: radius(16),   ),
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Icon(Icons.notification_add, color: PaintColor.iconColor2,),
              ).onTap(() {
                NotificationScreen().launch(context);
              }),
            ],
          ).paddingOnly(top: context.statusBarHeight + 16, left: 16, right: 16, bottom: 8),
        ),
      ),
    
    
    
      body: RefreshIndicator(
       backgroundColor: PaintColor.bgColor,
        onRefresh: () {
          return controller.fetchDashboardData(); // Refresh data
        },
        child: Obx(() { // Using Obx to reactively rebuild
          if (controller.isLoading.value) {
            return Loader(); // Show loader while data is loading
          }

          DashboardResponse mDashboardResponse = controller.dashboardResponse.value;

          return SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                16.height,
                AppTextField(
                  controller: mSearchCont,
                  textFieldType: TextFieldType.OTHER,
                  isValidationRequired: false,
                  autoFocus: false,
                  suffix: _getClearButton(),
                  decoration: defaultInputDecoration(context, label:  "Search", isFocusTExtField: true),
                  onTap: () {
                    hideKeyboard(context);
                    SearchScreen().launch(context);
                  },
                  onChanged: (value) {
                    _showClearButton = value.isNotEmpty; // Show clear button if there's text
                  },
                ).paddingSymmetric(horizontal: 16),
                16.height,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    mHeading("Body Part Exercises", onCall: () {
                      ViewBodyPartScreen().launch(context);
                    }),
                    HorizontalList(
                      physics: BouncingScrollPhysics(),
                      controller: mScrollController,
                      itemCount: mDashboardResponse.bodypart?.length ?? 0,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      spacing: 16,
                      itemBuilder: (context, index) {
                        return BodyPartComponent(bodyPartModel: mDashboardResponse.bodypart![index]);
                      },
                    ),
                  ],
                ).visible(mDashboardResponse.bodypart?.isNotEmpty ?? false),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    10.height,
                    mHeading( "Equipment Exercises", onCall: () {
                      ViewEquipmentScreen().launch(context);
                    }),
                    HorizontalList(
                      physics: BouncingScrollPhysics(),
                      itemCount: mDashboardResponse.equipment?.length ?? 0,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      spacing: 16,
                      itemBuilder: (context, index) {
                        return EquipmentComponent(mEquipmentModel: mDashboardResponse.equipment![index]);
                      },
                    ),
                  ],
                ).visible(mDashboardResponse.equipment?.isNotEmpty ?? false),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    10.height,
                    mHeading( "Workouts", onCall: () {
                      FilterWorkoutScreen().launch(context).then((value) {
                        controller.fetchDashboardData(); // Refresh data after navigation
                      });
                    }),
                    HorizontalList(
                      physics: BouncingScrollPhysics(),
                      itemCount: mDashboardResponse.workout?.length ?? 0,
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      spacing: 16,
                      itemBuilder: (context, index) {
                        return WorkoutComponent(
                          mWorkoutModel: mDashboardResponse.workout![index],
                          onCall: () {
                            // appStore.setLoading(true);
                            controller.fetchDashboardData(); // Optionally refresh data here
                          },
                        );
                      },
                    ),
                  ],
                ).visible(mDashboardResponse.workout?.isNotEmpty ?? false),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    10.height,
                    mHeading( "Levels", onCall: () {
                      ViewLevelScreen().launch(context);
                    }),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: mDashboardResponse.level?.length ?? 0,
                      itemBuilder: (context, index) {
                        return LevelComponent(mLevelModel: mDashboardResponse.level![index]);
                      },
                    ),
                    16.height,
                  ],
                ).visible(mDashboardResponse.level?.isNotEmpty ?? false)
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _getClearButton() {
    if (!_showClearButton) {
      return mSuffixTextFieldIconWidget(ic_search);
    }

    return IconButton(
      onPressed: () {
        mSearchCont.clear();
        _showClearButton = false; // Hide clear button after clearing
      },
      icon: Icon(Icons.clear),
    );
  }

  Widget mHeading(String? title, {bool? isSeeAll = false, Function? onCall}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title!, style: boldTextStyle(size: 18)).paddingSymmetric(horizontal: 16),
        IconButton(
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            icon: Icon(Icons.arrow_forward, size: 16),
            onPressed: () => onCall!()),
      ],
    );
  }
}
