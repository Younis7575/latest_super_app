import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:fuodz/weather/model/location_search.dart';
import 'package:fuodz/weather/model/weather_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

void saveTempUnit(String unit) async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString("TEMP_UNIT", unit);
}

Future<dynamic> getTempUnit() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var unit = prefs.getString("TEMP_UNIT");
  return Future<dynamic>.value(unit ?? "C");
}

Future<dynamic> getSavedLocation() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var stringValue = prefs.getString('LOCATION_LIST');
  List<LocationSuggestion> savedLocationList = [];
  if (stringValue != null) {
    savedLocationList = locationFromJson(stringValue);
  }
  return Future<dynamic>.value(savedLocationList);
}

Future<dynamic> getFavLocation() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  String? stringValue = prefs.getString('FAV_LOCATION');

  if (stringValue != null) {
    Map<String, dynamic> json = jsonDecode(stringValue);
    LocationSuggestion? fav = LocationSuggestion.fromJson(json);
    return Future<dynamic>.value(fav);
  }
}

List<LocationSuggestion> locationFromJson(String str) =>
    List<LocationSuggestion>.from(
        Safe.list(json.decode(str)).map((x) => LocationSuggestion.fromJson(Safe.map(x))));

setTheme(bool value) async {
  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  sharedPreferences.setBool("IS_DARK", value);
}

getTheme() async {
  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  return sharedPreferences.getBool("IS_DARK") ?? false;
}

saveWeatherDataList(List<WeatherData> dataList) async {
  String weatherDataList = jsonEncode(dataList);
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setString('WEATHER_DATA_LIST', weatherDataList);
}

Future<dynamic> getWeatherDataList() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  var stringValue = prefs.getString('WEATHER_DATA_LIST');
  List<WeatherData> savedLocationList = [];
  if (stringValue != null) {
    savedLocationList = weatherDataFromJson(stringValue);
  }
  return Future<dynamic>.value(savedLocationList);
}

List<WeatherData> weatherDataFromJson(String str) => List<WeatherData>.from(
    Safe.list(json.decode(str)).map((x) => WeatherData.fromJson(Safe.map(x))));
