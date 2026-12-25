import 'package:fuodz/fitness/screens/search_screen.dart';
import 'package:get/get.dart';
import 'package:fuodz/fitness/models/equipment_response.dart';
import 'package:fuodz/fitness/models/exercise_response.dart';
import 'package:fuodz/fitness/models/level_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class SearchController extends GetxController {
  var list = <CategoryModelList>[
    CategoryModelList(0, 'All', true),
    CategoryModelList(1, 'Equipments', false),
    CategoryModelList(2, 'Levels', false),
  ].obs;

  var mExerciseList = <ExerciseModel>[].obs;
  var mEquipmentList = <EquipmentModel>[].obs;
  var mLevelList = <LevelModel>[].obs;

  var page = 1.obs;
  var numPage = 0.obs;
  var isLastPage = false.obs;
  var showClearButton = false.obs;
  var mSearchValue = ''.obs;
  var isLoading = false.obs;

  void getExercise() async {
    isLoading.value = true;
    try {
      final value = await getExerciseApi(page: page.value, id: 0); // Modify as needed
      numPage.value = value.pagination!.totalPages!;
      isLastPage.value = false;
      if (page.value == 1) {
        mExerciseList.clear();
      }
      mExerciseList.addAll(value.data!);
    } catch (e) {
      isLastPage.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  void getEquipmentData() async {
    try {
      final value = await getEquipmentListApi(mPerPage: 100);
      mEquipmentList.addAll(value.data!);
    } catch (e) {
      // Handle error
    }
  }

  void getLevelData() async {
    try {
      final value = await getLevelListApi(mPerPage: 100);
      mLevelList.addAll(value.data!);
    } catch (e) {
      // Handle error
    }
  }

  void searchExercises() {
    getExercise();
  }
}
