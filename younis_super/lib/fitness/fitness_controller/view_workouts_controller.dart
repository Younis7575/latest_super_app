import 'package:get/get.dart';
import 'package:fuodz/fitness/models/workout_detail_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class ViewWorkoutsController extends GetxController {
  var workoutList = <WorkoutDetailModel>[].obs; // Observable list for workouts
  var isLoading = false.obs; // Observable loading state
  var page = 1.obs; // Current page
  int? numPage; // Total pages
  bool isLastPage = false; // Flag to check if it's the last page

  final bool? isFav;
  final bool? isAssign;

  ViewWorkoutsController({this.isFav, this.isAssign});

  @override
  void onInit() {
    super.onInit();
    fetchWorkoutData(); // Fetch data when initialized
  }

  void fetchWorkoutData() async {
    isLoading.value = true; // Set loading to true
    try {
      var response = await getWorkoutListApi(isFav, isAssign, page: page.value);
      isLoading.value = false; // Set loading to false
      numPage = response.pagination?.totalPages; // Get total pages

      if (page.value == 1) {
        workoutList.clear(); // Clear the list for the first page
      }
      workoutList.addAll(response.data!); // Add new workouts to the list
    } catch (e) {
      isLastPage = true; // Set last page flag on error
      isLoading.value = false; // Set loading to false
      // Handle error if needed
    }
  }

  void loadMoreWorkouts() {
    if (numPage != null && page.value < numPage!) {
      page.value++; // Increment the page
      fetchWorkoutData(); // Fetch data for the next page
    }
  }
}
