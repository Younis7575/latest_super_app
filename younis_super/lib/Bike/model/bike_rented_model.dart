class BikeRentedModel {
  String? message;
  Rental? rental;

  BikeRentedModel({this.message, this.rental});

  BikeRentedModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    rental =
        json['rental'] != null ? new Rental.fromJson(json['rental']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.rental != null) {
      data['rental'] = this.rental!.toJson();
    }
    return data;
  }
}

class Rental {
  String? bikeId;
  String? userId;
  String? rentalStartDate;
  String? rentalEndDate;
  String? updatedAt;
  String? createdAt;
  int? id;

  Rental(
      {this.bikeId,
      this.userId,
      this.rentalStartDate,
      this.rentalEndDate,
      this.updatedAt,
      this.createdAt,
      this.id});

  Rental.fromJson(Map<String, dynamic> json) {
    bikeId = json['bike_id'];
    userId = json['user_id'];
    rentalStartDate = json['rental_start_date'];
    rentalEndDate = json['rental_end_date'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['bike_id'] = this.bikeId;
    data['user_id'] = this.userId;
    data['rental_start_date'] = this.rentalStartDate;
    data['rental_end_date'] = this.rentalEndDate;
    data['updated_at'] = this.updatedAt;
    data['created_at'] = this.createdAt;
    data['id'] = this.id;
    return data;
  }
}
