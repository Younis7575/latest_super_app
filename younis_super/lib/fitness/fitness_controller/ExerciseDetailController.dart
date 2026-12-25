import 'package:get/get.dart';
import 'package:fuodz/fitness/models/exercise_detail_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';

class ExerciseDetailController extends GetxController {
  Rx<ExerciseDetailResponse?> exerciseModel = Rx<ExerciseDetailResponse?>(null);
  final int? exerciseId;

  ExerciseDetailController(this.exerciseId);

  @override
  void onInit() {
    super.onInit();
    fetchExerciseDetails();
  }

  void fetchExerciseDetails() async {
    exerciseModel.value = await geExerciseDetailApi(exerciseId);
  }
}
