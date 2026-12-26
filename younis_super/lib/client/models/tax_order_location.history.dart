
import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

TaxiOrderLocationHistory taxiOrderLocationHistoryFromJson(String str) =>
    TaxiOrderLocationHistory.fromJson(Safe.map(json.decode(str)));

String taxiOrderLocationHistoryToJson(TaxiOrderLocationHistory data) =>
    json.encode(data.toJson());

class TaxiOrderLocationHistory {
  TaxiOrderLocationHistory({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.name,
  });

  double latitude;
  double longitude;
  String address;
  String name;

  factory TaxiOrderLocationHistory.fromJson(Map<String, dynamic> json) =>
      TaxiOrderLocationHistory(
        latitude: Safe.dbl(json["latitude"] == null ? null : json["latitude"].toDouble()),
        longitude:
            Safe.dbl(json["longitude"] == null ? null : json["longitude"].toDouble()),
        address: Safe.str(json["address"] == null ? null : json["address"]),
        name: Safe.str(json["name"] == null ? null : json["name"]),
      );

  Map<String, dynamic> toJson() => {
        "latitude": latitude,
        "longitude": longitude,
        "address": address,
        "name": name,
      };
}
