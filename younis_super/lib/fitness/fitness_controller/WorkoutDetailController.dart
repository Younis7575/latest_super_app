import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
import 'package:fuodz/fitness/models/day_exercise_response.dart';
import 'package:fuodz/fitness/models/workout_detail_response.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:get/get.dart';

import 'package:get/get.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/models/day_exercise_response.dart';
import 'package:fuodz/fitness/models/workout_detail_response.dart';

import 'package:get/get.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/models/day_exercise_response.dart';
import 'package:fuodz/fitness/models/workout_detail_response.dart';

class WorkoutDetailController extends GetxController {
  var isLoading = false.obs;
  var isLastPage = false.obs;
  var currentTabIndex = 0.obs;
  var page = 1.obs;
  var mWorkoutDetailModel = WorkoutDetailModel().obs;
  var mDayExerciseList = <DayExerciseModel>[].obs;
  var mWorkoutDayList = <Workoutday>[].obs;

  void init(int? workoutId) async {
    await getWorkoutDetail(workoutId);
  }

  Future<void> getWorkoutDetail(int? workoutId) async {
    isLoading.value = true;
    try {
      var response = await getWorkoutDetailApi(workoutId);
      mWorkoutDetailModel.value = response.data!;
      mWorkoutDayList.value = response.workoutday!;
      if (mWorkoutDayList.isNotEmpty) {
        getDayExerciseData(mWorkoutDayList.first.id);
      }
    } catch (e) {
      // Handle error
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getDayExerciseData(int? dayId) async {
    if (dayId == null) return;
    isLoading.value = true;
    try {
      var response = await getDayExerciseApi(dayId);
      mDayExerciseList.value = response.data!;
    } catch (e) {
      isLastPage.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleFavorite() async {
    isLoading.value = true;
    try {
      Map req = {"workout_id": mWorkoutDetailModel.value.id};
      var response = await setWorkoutFavApi(req);
      mWorkoutDetailModel.value.isFavourite =
      mWorkoutDetailModel.value.isFavourite == 1 ? 0 : 1;
    } catch (e) {
      // Handle error
    } finally {
      isLoading.value = false;
    }
  }

  void setCurrentTabIndex(int index) {
    currentTabIndex.value = index;
    getDayExerciseData(mWorkoutDayList[index].id);
  }
}


