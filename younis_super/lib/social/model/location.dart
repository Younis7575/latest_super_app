import 'package:fuodz/utils/safe.dart';
class LocationModel {
  double latitude;
  double longitude;
  String name;

  LocationModel({
    required this.latitude,
    required this.longitude,
    required this.name,
  });

  factory LocationModel.fromJson(Map<String, dynamic> json) => LocationModel(
        latitude: Safe.dbl(json["latitude"]),
        longitude: Safe.dbl(json["longitude"]),
        name: Safe.str(json["name"]),
      );

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
    'name': name,
  };
}
