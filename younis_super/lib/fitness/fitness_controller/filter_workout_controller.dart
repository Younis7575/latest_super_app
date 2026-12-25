import 'package:get/get.dart';
import 'package:fuodz/fitness/models/level_response.dart';
import 'package:fuodz/fitness/models/workout_detail_response.dart';
import 'package:fuodz/fitness/models/workout_type_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_common.dart';

class FilterWorkoutController extends GetxController {
  var mWorkoutList = <WorkoutDetailModel>[].obs;
  var mLevelList = <LevelModel>[].obs;
  var mWorkoutTypeList = <WorkoutTypeModel>[].obs;

  var page = 1.obs;
  var numPage = 0.obs;
  var isLastPage = false.obs;
  var isLoading = false.obs;

  void setLoading(bool loading) {
    isLoading.value = loading;
  }

  Future<void> getWorkoutData({bool? isFilter, bool? isLevel = false, bool? isTypes = false, var ids}) async {
    setLoading(true);
    try {
      final response = await getWorkoutFilterListApi(page: page.value, isFilter: isFilter, isLevel: isLevel, isType: isTypes, ids: ids);
      numPage.value = response.pagination!.totalPages!;
      isLastPage.value = false;
      if (page.value == 1) {
        mWorkoutList.clear();
      }
      mWorkoutList.addAll(response.data!);
    } catch (e) {
      isLastPage.value = true;
    } finally {
      setLoading(false);
    }
  }

  Future<void> getWorkoutTypeData() async {
    try {
      final response = await getWorkoutTypeListApi(mPerPage: 100);
      mWorkoutTypeList.addAll(response.data!);
    } catch (e) {
      setLoading(false);
    } finally {
      await getLevelData();
    }
  }

  Future<void> getLevelData() async {
    try {
      final response = await getLevelListApi(mPerPage: 100);
      mLevelList.addAll(response.data!);
    } catch (e) {
      setLoading(false);
    } finally {
      setLoading(false);
    }
  }

  Future<void> setWorkout(int? id, int? isFavourite) async {
    setLoading(true);
    try {
      Map req = {"workout_id": id};
      final value = await setWorkoutFavApi(req);
      toast(value.message);
      if (isFavourite == 1) {
        isFavourite = 0;
      } else {
        isFavourite = 1;
      }
      await getWorkoutData();
    } catch (e) {
      setLoading(false);
    } finally {
      setLoading(false);
    }
  }

  @override
  void onInit() {
    super.onInit();
    getWorkoutData();
    getWorkoutTypeData();
  }
}
