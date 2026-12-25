import 'package:flutter/material.dart';
import 'package:fuodz/services/location.service.dart';
import 'package:get/get.dart';
import 'package:fuodz/weather/model/location_search.dart';
import 'package:fuodz/weather/model/weather_data.dart';
import 'package:fuodz/weather/service/weather_service.dart';
import 'package:fuodz/weather/utils/network.dart';
import 'package:fuodz/weather/utils/shared_pref.dart';

class WeatherController extends GetxController {
  var weatherData = WeatherData().obs;
  var isLoading = false.obs;
  var savedLocationList = <LocationSuggestion>[].obs;
  var selectedLocation = Rxn<LocationSuggestion>();
  var favoriteLocation = Rxn<LocationSuggestion>();
  var tempUnit = ''.obs;
  var isEmpty = false.obs;
  var saveData = true.obs;

  @override
  void onInit() {
    super.onInit();
  }

  getWeatherData(BuildContext context, double lat, double lng) async {
    isLoading(true);
    weatherData.value =
        await WeatherDataService.getWeatherData(context, lat, lng);
    isLoading(false);
    update();
  }

  setSelectedLocation(BuildContext context, LocationSuggestion loc) {
    isLoading(true);
    selectedLocation.value = loc;
    if (selectedLocation.value != null) {
      getWeatherData(context, selectedLocation.value!.lat ?? 0,
          selectedLocation.value!.lon ?? 0);
    }
  }

  getLocationList(BuildContext context, bool fromSearch) async {
    isEmpty(false);
    isLoading(true);
    savedLocationList.value = await getSavedLocation();
    favoriteLocation.value = await getFavLocation();
    tempUnit.value = await getTempUnit() ?? "C";

    if (favoriteLocation.value != null && !fromSearch) {
      getWeatherData(
          context,
          LocationService.currenctAddress?.coordinates!.latitude ?? 0.0,
          LocationService.currenctAddress?.coordinates!.longitude ?? 0.0);
    } else if (savedLocationList.isNotEmpty) {
      selectedLocation.value = savedLocationList.last;
      getWeatherData(
          context,
          LocationService.currenctAddress?.coordinates!.latitude ?? 0.0,
          LocationService.currenctAddress?.coordinates!.longitude ?? 0.0);
    } else {
      isEmpty(true);
    }
    isLoading(false);
  }

  List<LocationSuggestion> getSavedList() {
    return savedLocationList;
  }

  setIsEmpty(bool value) {
    isEmpty(value);
  }

  setTempUnit(String unit) {
    tempUnit.value = unit;
  }

  setIsLoading(bool value) {
    isLoading(value);
  }

  getAllDataSave(BuildContext context) async {
    bool networkResults = await NetworkHelper.checkNetwork();

    if (saveData.value && networkResults) {
      List<WeatherData> list = [];
      List<LocationSuggestion> locList = await getSavedLocation();

      for (var element in locList) {
        WeatherData wd = await WeatherDataService.getWeatherData(
            context, element.lat ?? 0, element.lon ?? 0);
        list.add(wd);
      }

      saveWeatherDataList(list);
      saveData(false);
    } else {
      print('nothing to save');
    }
  }

  setSaveData(bool value) {
    saveData(value);
  }
}
