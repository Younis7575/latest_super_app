import 'package:fuodz/constants/keys.dart';
import 'package:flutter/material.dart';
import 'package:fuodz/weather/model/language.dart';

class Config {
  /// app version
  static String appVersion = "1.0.0";

  /// configure weather api
  // weather api base URL
  static String baseURL = "https://api.weatherapi.com/v1";
  // api key
  static String apiKey = weatherApiKey;
  // no of previous days data
  static String noOfDays = "3";
  // api endpoints
  static String fetchWeatherData = baseURL + "/forecast.json?key=" + apiKey;
  static String searchLocation = baseURL + "/search.json?key=" + apiKey;

  /// configure language options
  static List<Language> languages = [
    Language("English", 'en'),
    Language("සිංහල", "si"),
  ];

  static List<Locale> supportedLocales = [Locale('en'), Locale('si')];
}
