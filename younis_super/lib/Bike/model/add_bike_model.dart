class AddBikeModel {
  String? message;
  Data? data;

  AddBikeModel({this.message, this.data});

  AddBikeModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    data = json['data'] != null ? new Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  String? carName;
  String? carModel;
  String? carType;
  String? sitNumber;
  String? carColor;
  String? carBuyDate;
  String? carDetails;
  String? carNumber;
  String? rentPrice;
  String? carOwnerName;
  String? ownerId;
  int? rentStatus;
  String? updatedAt;
  String? createdAt;
  int? id;

  Data(
      {this.carName,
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
      this.rentStatus,
      this.updatedAt,
      this.createdAt,
      this.id});

  Data.fromJson(Map<String, dynamic> json) {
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
    rentStatus = json['rent_status'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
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
    data['rent_status'] = this.rentStatus;
    data['updated_at'] = this.updatedAt;
    data['created_at'] = this.createdAt;
    data['id'] = this.id;
    return data;
  }
}
