import 'package:fuodz/utils/safe.dart';
class BikeSearchModel {
  String? message;
  List<Data>? data;

  BikeSearchModel({this.message, this.data});

  BikeSearchModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(Safe.map(v)));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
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

  Data(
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

  Data.fromJson(Map<String, dynamic> json) {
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
