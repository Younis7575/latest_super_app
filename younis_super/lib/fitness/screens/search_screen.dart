import 'package:fuodz/constants/ui_data/super_look.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/components/exercise_component.dart';
import 'package:fuodz/fitness/extensions/common.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/screens/no_data_screen.dart';
import 'package:fuodz/fitness/components/search_categorywise_bottomsheet.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_wrap.dart';
import 'package:fuodz/fitness/extensions/app_text_field.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/horizontal_list.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/main.dart';
import 'package:fuodz/fitness/models/equipment_response.dart';
import 'package:fuodz/fitness/models/exercise_response.dart';
import 'package:fuodz/fitness/models/level_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/components/exercise_component.dart';
import 'package:fuodz/fitness/components/search_categorywise_bottomsheet.dart';
import 'package:fuodz/fitness/extensions/app_text_field.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/horizontal_list.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/models/equipment_response.dart';
import 'package:fuodz/fitness/models/exercise_response.dart';
import 'package:fuodz/fitness/models/level_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:fuodz/fitness/utils/app_common.dart';
import 'package:fuodz/fitness/utils/app_images.dart';
import 'package:velocity_x/velocity_x.dart';

import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:flutter_vector_icons/flutter_vector_icons.dart';
import 'package:fuodz/fitness/components/exercise_component.dart';
import 'package:fuodz/fitness/extensions/common.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
import 'package:fuodz/fitness/screens/no_data_screen.dart';
import 'package:fuodz/fitness/components/search_categorywise_bottomsheet.dart';
import 'package:fuodz/fitness/extensions/animatedList/animated_list_view.dart';
import 'package:fuodz/fitness/extensions/app_text_field.dart';
import 'package:fuodz/fitness/extensions/constants.dart';
import 'package:fuodz/fitness/extensions/decorations.dart';
import 'package:fuodz/fitness/extensions/horizontal_list.dart';
import 'package:fuodz/fitness/extensions/loader_widget.dart';
import 'package:fuodz/fitness/extensions/text_styles.dart';
import 'package:fuodz/fitness/models/equipment_response.dart';
import 'package:fuodz/fitness/models/exercise_response.dart';
import 'package:fuodz/fitness/models/level_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_colors.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/utils/app_common.dart';

class SearchController extends GetxController {
  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  var exerciseList = <ExerciseModel>[].obs;
  var equipmentList = <EquipmentModel>[].obs;
  var levelList = <LevelModel>[].obs;
  var selectedCategoryList = <CategoryModelList>[].obs;

  int page = 1;
  int? totalPage;
  bool isLastPage = false;
  bool showClearButton = false;
  bool isSearch = false;
  String searchValue = "";

  @override
  void onInit() {
    super.onInit();
    initCategories();
    fetchExercises(); // Fetch exercises on initialization
    fetchEquipmentData(); // Fetch equipment data on initialization
    fetchLevelData(); // Fetch level data on initialization
    scrollController.addListener(scrollListener);
    searchController.addListener(onSearchChanged);
  }

  void initCategories() {
    selectedCategoryList.add(CategoryModelList(0, 'All', true));
    selectedCategoryList.add(CategoryModelList(1, 'Equipments', false));
    selectedCategoryList.add(CategoryModelList(2, 'Levels', false));
  }

  void scrollListener() {
    if (scrollController.position.pixels == scrollController.position.maxScrollExtent) {
      if (page < (totalPage ?? 1)) {
        page++;
        fetchExercises();
      }
    }
  }

  void onSearchChanged() {
    showClearButton = searchController.text.isNotEmpty;
    update();
  }

  Future<void> fetchExercises({bool isFilter = false, var ids}) async {
    // appStore.setLoading(true);
    try {
      final value = await getExerciseApi(page: page, isFilter: isFilter, ids: ids, mSearchValue: searchValue);
      totalPage = value.pagination!.totalPages;
      if (page == 1) exerciseList.clear();
      exerciseList.addAll(value.data!);
    } catch (e) {
      isLastPage = true;
    } finally {
      // appStore.setLoading(false);
      update();
    }
  }

  Future<void> fetchEquipmentData() async {
    try {
      final value = await getEquipmentListApi(mPerPage: 100);
      equipmentList.addAll(value.data!);
    } catch (e) {
      // appStore.setLoading(false);
    }
  }

  Future<void> fetchLevelData() async {
    try {
      final value = await getLevelListApi(mPerPage: 100);
      levelList.addAll(value.data!);
    } catch (e) {
      // appStore.setLoading(false);
    }
  }

  void clearSearch() {
    searchController.clear();
    searchValue = "";
    isSearch = false;
    fetchExercises();
    update();
  }
}

class SearchScreen extends StatelessWidget {
  final SearchController controller = Get.put(SearchController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: controller.scrollController,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(height: 30),
              Row(
                children: [
                  IconButton(
                    icon: Icon( Octicons.chevron_left, color: primaryColor, size: 28),
                    onPressed: () => Navigator.pop(context),
                  ),
                  SizedBox(width: 16),
                  AppTextField(
                    controller: controller.searchController,
                    textFieldType: TextFieldType.OTHER,
                    isValidationRequired: true,
                    decoration: defaultInputDecoration(context, label: 'Search Exercise'),
                    onChanged: (v) {
                      controller.searchValue = v;
                      controller.isSearch = true;
                      controller.fetchExercises();
                    },
                    suffix: _getClearButton(controller),
                  ).expand(),
                ],
              ).paddingSymmetric(horizontal: 16, vertical: 16),
              HorizontalList(
                itemCount: controller.selectedCategoryList.length,
                padding: EdgeInsets.only(left: 16, right: 8),
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () async {
                      controller.selectedCategoryList.forEach((category) {
                        category.select = false;
                      });
                      controller.selectedCategoryList[index].select = true;
                      if (controller.selectedCategoryList[index].id == 0) {
                        controller.isSearch = false;
                        controller.fetchExercises(isFilter: true);
                      } else {
                        await showModalBottomSheet(
                          isScrollControlled: true,
                          context: context,
                          useSafeArea: true,
                          backgroundColor: context.cardColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: radiusOnly(topRight: 18, topLeft: 18),
                          ),
                          builder: (BuildContext context) {
                            return SearchCategoryBottomSheet(
                              listId: controller.selectedCategoryList[index].id,
                              mEquipmentList: controller.equipmentList,
                              mLevelList: controller.levelList,
                              onCall: (List<int> mList) {
                                controller.isSearch = false;
                                controller.exerciseList.clear();
                                controller.page = 1;
                                controller.fetchExercises(
                                  isFilter: true,
                                  ids: mList.join(','),
                                );
                              },
                            );
                          },
                        );
                      }
                      controller.update();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                      decoration: boxDecorationWithRoundedCorners(
                        borderRadius: radius(24),
                        backgroundColor: controller.selectedCategoryList[index].select! ? SuperLook.raised : context.scaffoldBackgroundColor,
                        border: Border.all(color: controller.selectedCategoryList[index].select! ? primaryColor : context.dividerColor),
                      ),
                      child: Text(
                        controller.selectedCategoryList[index].title!,
                        style: secondaryTextStyle(color: controller.selectedCategoryList[index].select! ? Colors.white : textSecondaryColorGlobal),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 16),
              Obx(() {
                return controller.exerciseList.isNotEmpty
                    ? AnimatedListView(
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: controller.exerciseList.length,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    return ExerciseComponent(mExerciseModel: controller.exerciseList[index]);
                  },
                )
                    : SizedBox(
                  child: NoDataScreen(mTitle: 'No Exercises Found').center(),
                );
              }),
            ]),
          ),
          Builder(builder: (_) {
            return Loader().center();
          }),
        ],
      ),
    );
  }

  Widget _getClearButton(SearchController controller) {
    if (!controller.showClearButton) {
      return Icon(Icons.search);
    }

    return IconButton(
      onPressed: () {
        controller.clearSearch();
      },
      icon: Icon(Icons.clear),
    );
  }
}

class CategoryModelList {
  int? id;
  String? title;
  bool? select;

  CategoryModelList(this.id, this.title, this.select);
}


