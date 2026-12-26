import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/fitness_controller/filter_workout_controller.dart';
import 'package:fuodz/fitness/screens/no_data_screen.dart';
import 'package:fuodz/fitness/screens/subscribe_screen.dart';
import 'package:fuodz/fitness/screens/workout_detail_screen.dart';
import 'package:fuodz/fitness/components/filter_workout_bottomsheet.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/horizontal_list.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/level_response.dart';
import 'package:fuodz/fitness/models/workout_detail_response.dart';
import 'package:fuodz/fitness/models/workout_type_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_images.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/screens/no_data_screen.dart';
import 'package:fuodz/fitness/screens/subscribe_screen.dart';
import 'package:fuodz/fitness/screens/workout_detail_screen.dart';
import 'package:fuodz/fitness/components/filter_workout_bottomsheet.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/colors.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/widgets.dart';
import 'package:fuodz/fitness/models/workout_detail_response.dart';
import 'package:fuodz/fitness/main.dart';

class FilterWorkoutScreen extends StatelessWidget {
  final int? id;
  final FilterWorkoutController controller = Get.put(FilterWorkoutController());

  FilterWorkoutScreen({super.key, this.id});

  final List<WorkoutFilterList> list = [
    WorkoutFilterList(0, "All", true),
    WorkoutFilterList(1, "WorkoutType", false),
    WorkoutFilterList(2, "WorkoutLevel", false),
  ];

  @override
  Widget build(BuildContext context) {
    var width = 200;
    var height = 185.0;

    return Scaffold(
      appBar: appBarWidget("Workouts", elevation: 0, context: context),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                HorizontalList(
                  itemCount: list.length,
                  padding: EdgeInsets.only(left: 16, right: 8),
                  itemBuilder: (context, index) {
                    return Container( 
                      padding:
                          EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: boxDecorationWithRoundedCorners(
                        backgroundColor: list[index].select!
                            ? SuperLook.raised
                            : context.scaffoldBackgroundColor,
                        borderRadius: radius(24),
                        border: Border.all(
                            color: list[index].select!
                                ? primaryColor
                                : Colors.grey),
                      ),
                      child: Text(
                        list[index].title.toString(),
                        style: secondaryTextStyle(
                            color: list[index].select!
                                ? Colors.white
                                : Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ).onTap(() async {
                      for (int i = 0; i < list.length; i++) {
                        list[i].select = i == index;
                      }
                      if (list[index].id == 0) {
                        controller.getWorkoutData(isFilter: true);
                      } else {
                        await showModalBottomSheet(
                          isScrollControlled: true,
                          context: context,
                          useSafeArea: true,
                          // backgroundColor: appStore.isDarkMode ? cardDarkColor : context.cardColor,
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  radiusOnly(topRight: 18, topLeft: 18)),
                          builder: (BuildContext context) {
                            return FilterWorkoutBottomSheet(
                              listId: list[index].id,
                              mLevelList: controller.mLevelList,
                              mWorkoutTypesList: controller.mWorkoutTypeList,
                              onCall: (List<int> mList) {
                                controller.getWorkoutData(
                                  isFilter: true,
                                  ids: mList
                                      .toString()
                                      .removeAllWhiteSpace()
                                      .replaceAll("[", "")
                                      .replaceAll("]", "")
                                      .trim(),
                                  isTypes: list[index].id == 1 ? true : false,
                                  isLevel: list[index].id == 2 ? true : false,
                                );
                              },
                            );
                          },
                        );
                      }
                    });
                  },
                ),
                SizedBox(height: 16),
                Obx(() {
                  return controller.mWorkoutList.isNotEmpty
                      ? AnimatedListView(
                          shrinkWrap: true,
                          controller: ScrollController(),
                          itemCount: controller.mWorkoutList.length,
                          padding:
                              EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemBuilder: (context, int i) {
                            return InkWell(
                              highlightColor: Colors.transparent,
                              splashColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                              onTap: () {
                                // controller.mWorkoutList[i].isPremium == 1
                                //     ? userStore.isSubscribe == 0
                                //     ? SubscribeScreen().launch(context)
                                //     : WorkoutDetailScreen(id: controller.mWorkoutList[i].id, mWorkoutModel: controller.mWorkoutList[i]).launch(context)
                                //     :
                                WorkoutDetailScreen(
                                        id: controller.mWorkoutList[i].id,
                                        mWorkoutModel:
                                            controller.mWorkoutList[i])
                                    .launch(context);
                              },
                              child: Stack(
                                children: [
                                  cachedImage(
                                    controller.mWorkoutList[i].workoutImage
                                        .validate(),
                                    height: height,
                                    fit: BoxFit.cover,
                                  ).cornerRadiusWithClipRRect(16),
                                  // mBlackEffect(width, height, radiusValue: 16),
                                  Positioned(
                                    left: 16,
                                    top: 8,
                                    right: 12,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        controller.mWorkoutList[i].isPremium ==
                                                1
                                            ? mPro()
                                            : SizedBox(),
                                        Container(
                                          decoration:
                                              boxDecorationWithRoundedCorners(
                                            backgroundColor:
                                                Colors.white.withOpacity(0.5),
                                            boxShape: BoxShape.circle,
                                          ),
                                          padding: EdgeInsets.all(5),
                                          child: Image.asset(
                                            controller.mWorkoutList[i]
                                                        .isFavourite ==
                                                    1
                                                ? ic_favorite_fill
                                                : ic_favorite,
                                            color: controller.mWorkoutList[i]
                                                        .isFavourite ==
                                                    1
                                                ? primaryColor
                                                : white,
                                            width: 20,
                                            height: 20,
                                          ).center(),
                                        ).onTap(() {
                                          controller.setWorkout(
                                              controller.mWorkoutList[i].id
                                                  .validate(),
                                              controller
                                                  .mWorkoutList[i].isFavourite);
                                        }),
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    left: 16,
                                    right: 16,
                                    bottom: 16,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          controller.mWorkoutList[i].title
                                              .validate(),
                                          style: boldTextStyle(color: white),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          controller.mWorkoutList[i].levelId
                                              .toString(),
                                          style:
                                              secondaryTextStyle(color: white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                      : NoDataScreen()
                          .center()
                          .visible(!controller.isLoading.value);
                }),
                SizedBox(height: 50),
              ],
            ),
          ),
          // LoaderWidget().center().visible(controller.isLoading.value),
        ],
      ),
    );
  }
}

class WorkoutFilterList {
  final int id;
  final String title;
  bool? select;

  WorkoutFilterList(this.id, this.title, this.select);
}
