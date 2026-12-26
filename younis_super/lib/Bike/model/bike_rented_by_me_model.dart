import 'package:fuodz/utils/safe.dart';
class BikeRentedByMeModel {
  List<RentedBikes>? rentedBikes;

  BikeRentedByMeModel({this.rentedBikes});

  BikeRentedByMeModel.fromJson(Map<String, dynamic> json) {
    if (json['rented_bikes'] != null) {
      rentedBikes = <RentedBikes>[];
      json['rented_bikes'].forEach((v) {
        rentedBikes!.add(new RentedBikes.fromJson(Safe.map(v)));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.rentedBikes != null) {
      data['rented_bikes'] = this.rentedBikes!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class RentedBikes {
  int? id;
  int? bikeId;
  int? userId;
  String? rentalStartDate;
  String? rentalEndDate;
  String? createdAt;
  String? updatedAt;
  Bike? bike;

  RentedBikes(
      {this.id,
      this.bikeId,
      this.userId,
      this.rentalStartDate,
      this.rentalEndDate,
      this.createdAt,
      this.updatedAt,
      this.bike});

  RentedBikes.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    bikeId = json['bike_id'];
    userId = json['user_id'];
    rentalStartDate = json['rental_start_date'];
    rentalEndDate = json['rental_end_date'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    bike = json['bike'] != null ? new Bike.fromJson(json['bike']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['bike_id'] = this.bikeId;
    data['user_id'] = this.userId;
    data['rental_start_date'] = this.rentalStartDate;
    data['rental_end_date'] = this.rentalEndDate;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.bike != null) {
      data['bike'] = this.bike!.toJson();
    }
    return data;
  }
}

class Bike {
  int? id;
  String? carName;
  String? carModel;
  String? carType;
  int? sitNumber;
  String? carColor;
  String? carBuyDate;
  String? carDetails;
  String? carNumber;
  int? rentPrice;
  String? carOwnerName;
  int? ownerId;
  int? rentorId;
  String? carPic;
  int? rentStatus;
  String? createdAt;
  String? updatedAt;

  Bike(
      {this.id,
      this.carName,
      this.carModel,
      this.carType,
      this.sitNumber,
      this.carColor,
      this.carBuyDate,
      this.carDetails,
      this.carNumber,
      this.rentPrice,
      this.carOwnerName,
      this.ownerId,
      this.rentorId,
      this.carPic,
      this.rentStatus,
      this.createdAt,
      this.updatedAt});

  Bike.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    carName = json['car_name'];
    carModel = json['car_model'];
    carType = json['car_type'];
    sitNumber = json['sit_number'];
    carColor = json['car_color'];
    carBuyDate = json['car_buy_date'];
    carDetails = json['car_details'];
    carNumber = json['car_number'];
    rentPrice = json['rent_price'];
    carOwnerName = json['car_owner_name'];
    ownerId = json['owner_id'];
    rentorId = json['rentor_id'];
    carPic = json['car_pic'];
    rentStatus = json['rent_status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['car_name'] = this.carName;
    data['car_model'] = this.carModel;
    data['car_type'] = this.carType;
    data['sit_number'] = this.sitNumber;
    data['car_color'] = this.carColor;
    data['car_buy_date'] = this.carBuyDate;
    data['car_details'] = this.carDetails;
    data['car_number'] = this.carNumber;
    data['rent_price'] = this.rentPrice;
    data['car_owner_name'] = this.carOwnerName;
    data['owner_id'] = this.ownerId;
    data['rentor_id'] = this.rentorId;
    data['car_pic'] = this.carPic;
    data['rent_status'] = this.rentStatus;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
