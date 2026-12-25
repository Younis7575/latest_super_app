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
      id: json['id'],
      code: json['code'] ?? "",
      name: json['name'],
      email: json['email'] ?? "",
      phone: json['phone'] ?? "",
      countryCode: json['country_code'] ?? "",
      photo: json['photo'] ?? "",
      role: json['role_name'] ?? "driver",
      rating: double.tryParse(json['rating'].toString()) ?? 3,
      vehicle:
          json['vehicle'] != null ? Vehicle.fromJson(json['vehicle']) : null,
      //
      rawPhone: json['raw_phone'],
      walletAddress: json['wallet_address'] ?? "", inOnline: false,
    );
  }
}
