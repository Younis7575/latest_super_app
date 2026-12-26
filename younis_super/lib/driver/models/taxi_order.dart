// To parse this JSON data, do
//
//     final taxiOrder = taxiOrderFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';
import 'package:fuodz/driver/models/currency.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:supercharged/supercharged.dart';

TaxiOrder taxiOrderFromJson(String str) => TaxiOrder.fromJson(Safe.map(json.decode(str)));

String taxiOrderToJson(TaxiOrder data) => json.encode(data.toJson());

class TaxiOrder {
  TaxiOrder({
    required this.id,
    required this.orderId,
    required this.vehicleTypeId,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.pickupAddress,
    required this.dropoffLatitude,
    required this.dropoffLongitude,
    required this.dropoffAddress,
    required this.createdAt,
    required this.updatedAt,
    this.currency,
  });

  int id;
  int orderId;
  int vehicleTypeId;
  String pickupLatitude;
  String pickupLongitude;
  String pickupAddress;
  String dropoffLatitude;
  String dropoffLongitude;
  String dropoffAddress;
  DateTime createdAt;
  DateTime updatedAt;
  Currency? currency;

  factory TaxiOrder.fromJson(Map<String, dynamic> json) => TaxiOrder(
        id: Safe.integer(json["id"]),
        orderId: Safe.integer(json["order_id"]),
        vehicleTypeId: Safe.integer(json["vehicle_type_id"]),
        pickupLatitude: Safe.str(json["pickup_latitude"]),
        pickupLongitude: Safe.str(json["pickup_longitude"]),
        pickupAddress: Safe.str(json["pickup_address"]),
        dropoffLatitude: Safe.str(json["dropoff_latitude"]),
        dropoffLongitude: Safe.str(json["dropoff_longitude"]),
        dropoffAddress: Safe.str(json["dropoff_address"]),
        createdAt: Safe.date(Safe.str(json["created_at"])),
        updatedAt: Safe.date(Safe.str(json["updated_at"])),
        currency: json["currency"] != null
            ? Currency.fromJSON(json["currency"])
            : null,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "order_id": orderId,
        "vehicle_type_id": vehicleTypeId,
        "pickup_latitude": pickupLatitude,
        "pickup_longitude": pickupLongitude,
        "pickup_address": pickupAddress,
        "dropoff_latitude": dropoffLatitude,
        "dropoff_longitude": dropoffLongitude,
        "dropoff_address": dropoffAddress,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "currency": currency != null ? currency?.toJson() : null,
      };

  LatLng get pickupLatLng {
    return LatLng(
      pickupLatitude.toDouble()!,
      pickupLongitude.toDouble()!,
    );
  }

  LatLng get dropoffLatLng {
    return LatLng(
      dropoffLatitude.toDouble()!,
      dropoffLongitude.toDouble()!,
    );
  }

  get startTime {
    return DateFormat("h:m a").format(this.createdAt);
  }

  get endTime {
    return DateFormat("h:m a").format(this.updatedAt);
  }
}
