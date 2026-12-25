import 'package:get/get.dart';
import 'package:fuodz/fitness/models/exercise_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class ExerciseListController extends GetxController {
  ExerciseListController({this.isBodyPart, this.isLevel, this.isEquipment, this.id});

  /// What the user tapped: one body part, level or equipment.
  final bool? isBodyPart;
  final bool? isLevel;
  final bool? isEquipment;
  final int? id;

  var exerciseList = <ExerciseModel>[].obs; // Observable list
  var isLoading = false.obs; // Observable loading state
  var page = 1.obs; // Current page
  var numPage = 0.obs; // Total number of pages
  var isLastPage = false.obs; // Flag for last page
  var searchValue = ''.obs; // Search value

  @override
  void onInit() {
    super.onInit();
    fetchExercises();
  }

  void fetchExercises() async {
    isLoading.value = true;
    try {
      final response = await getExerciseApi(
        page: page.value,
        mSearchValue: searchValue.value,
        isBodyPart: isBodyPart,
        isLevel: isLevel,
        isEquipment: isEquipment,
        id: id,
      );
      isLoading.value = false;
      numPage.value = response.pagination!.totalPages!;

      if (page.value == 1) {
        exerciseList.clear(); // Clear existing data on new search
      }
      exerciseList.addAll(response.data!);
    } catch (e) {
      isLoading.value = false;
      // Handle error
    }
  }

  void loadMore() {
    if (!isLastPage.value && page.value < numPage.value) {
      page.value++;
      fetchExercises();
    }
  }
}
