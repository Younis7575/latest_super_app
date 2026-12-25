import 'package:fuodz/weather/model/alerts.dart';
import 'package:fuodz/weather/model/current.dart';
import 'package:fuodz/weather/model/forecast.dart';
import 'package:fuodz/weather/model/location.dart';

class WeatherData {
  Location? location;
  Current? current;
  Forecast? forecast;
  Alerts? alerts;

  WeatherData({this.location, this.current, this.forecast, this.alerts});

  WeatherData.fromJson(Map<String, dynamic> json) {
    location =
        json['location'] != null ? Location.fromJson(json['location']) : null;
    current =
        json['current'] != null ? Current.fromJson(json['current']) : null;
    forecast =
        json['forecast'] != null ? Forecast.fromJson(json['forecast']) : null;
    alerts = json['alerts'] != null ? Alerts.fromJson(json['alerts']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (location != null) {
      data['location'] = location!.toJson();
    }
    if (current != null) {
      data['current'] = current!.toJson();
    }
    if (forecast != null) {
      data['forecast'] = forecast!.toJson();
    }
    if (alerts != null) {
      data['alerts'] = alerts!.toJson();
    }
    return data;
  }
}
