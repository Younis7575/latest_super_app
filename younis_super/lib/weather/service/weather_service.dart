import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fuodz/weather/model/weather_data.dart';
import 'package:fuodz/weather/translations/locale_keys.g.dart';
import 'package:fuodz/weather/utils/config.dart';
import 'package:fuodz/weather/utils/network.dart';
import 'package:fuodz/weather/utils/shared_pref.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

class WeatherDataService {
  static getWeatherData(BuildContext context, double lat, double lng) async {
    print("fff");
    String url =
        "${Config.fetchWeatherData}&q=$lat,$lng&days=${Config.noOfDays}&aqi=yes&lang=en";

    bool networkResults = await NetworkHelper.checkNetwork();

    if (networkResults) {
      // try {
      http.Response response = await http.get(Uri.parse(url), headers: {
        "Accept": "application/json",
      });
      int responseCode = response.statusCode;
      Map<String, dynamic> responseJson =
          json.decode(utf8.decode(response.bodyBytes));

      print(response.body);
      if (responseCode == 200) {
        WeatherData _weatherData = WeatherData.fromJson(responseJson);
        return _weatherData;
      } else {
        print("-->Something went wrong $responseCode");
        NetworkHelper.showAlert(
            context, LocaleKeys.error.tr, LocaleKeys.error_text.tr);
      }
      //   } catch (e) {
      //     print("-->Something went wrong $e");
      //     NetworkHelper.showAlert(
      //         context, LocaleKeys.error.tr, LocaleKeys.error_text.tr);
      //   }
      // } else {
      //   print("-->No internet connection");
      //   NetworkHelper.showAlert(
      //       context, LocaleKeys.no_int_title.tr, LocaleKeys.no_int_sub.tr);
      //   List<WeatherData> list = await getWeatherDataList();
      //   WeatherData weatherData = WeatherData();
      //   if (list.isNotEmpty) {
      //     list.forEach((element) {
      //       if (element.location?.lat == lat && element.location?.lon == lng) {
      //         weatherData = element;
      //       }
      //     });
      //     await Future.delayed(Duration(seconds: 1));
      //     return weatherData;
      //     //return list.first;
      //   }
    }
  }
}
