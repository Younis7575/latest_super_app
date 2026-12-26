import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/client/models/user.dart';
import 'package:fuodz/client/models/vehicle.dart';

class Driver extends User {
  Vehicle? vehicle;
  double rating;
  bool inOnline = false;
  Driver({
    required int id,
    String? code,
    required String name,
    required String email,
    required String phone,
    bool isTaxiDriver = false,
    String? rawPhone,
    required String countryCode,
    required String photo,
    required String role,
    required String walletAddress,
    this.vehicle,
    required this.rating,
    required this.inOnline,
  }) : super(
          rating: rating,
          id: id,
          isOnline: inOnline,
          code: code,
          name: name,
          isTaxiDriver: isTaxiDriver,
          email: email,
          phone: phone,
          rawPhone: rawPhone,
          countryCode: countryCode,
          photo: photo,
          role: role,
          walletAddress: walletAddress,
        );

  //create fatory method to convert json to object
  factory Driver.fromJson(Map<String, dynamic> json) {
    return Driver(
      id: Safe.integer(json['id']),
      code: json['code'] ?? "",
      name: Safe.str(json['name']),
      email: Safe.str(json['email'] ?? ""),
      phone: Safe.str(json['phone'] ?? ""),
      countryCode: Safe.str(json['country_code'] ?? ""),
      photo: Safe.str(json['photo'] ?? ""),
      role: Safe.str(json['role_name'] ?? "driver"),
      rating: double.tryParse(json['rating'].toString()) ?? 3,
      vehicle:
          json['vehicle'] != null ? Vehicle.fromJson(json['vehicle']) : null,
      //
      rawPhone: json['raw_phone'],
      walletAddress: Safe.str(json['wallet_address'] ?? ""), inOnline: false,
    );
  }
}
