import 'package:fuodz/utils/safe.dart';
class Vehicle {
  int id;
  String reg_no;
  String color;
  String carMake;
  String carModel;

  Vehicle({
    required this.id,
    required this.reg_no,
    required this.color,
    required this.carMake,
    required this.carModel,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: Safe.integer(json['id']),
      reg_no: Safe.str(json['reg_no']),
      color: Safe.str(json['color']),
      carMake: Safe.str(json['car_model']?['car_make']?["name"] ?? ""),
      carModel: Safe.str(json['car_model']?["name"] ?? ""),
    );
  }
  //
  String get vehicleInfo {
    return "$color $carMake $carModel";
  }
}
