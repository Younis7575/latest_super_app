import 'package:fuodz/utils/safe.dart';
class AllFavouriteModel {
  UserId? userId;
  int? totalFavorites;
  List<Favorites>? favorites;

  AllFavouriteModel({this.userId, this.totalFavorites, this.favorites});

  AllFavouriteModel.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'] != null ? UserId.fromJson(json['user_id']) : null;
    totalFavorites = json['total_favorites'];
    if (json['favorites'] != null) {
      favorites = <Favorites>[];
      json['favorites'].forEach((v) {
        favorites!.add(Favorites.fromJson(Safe.map(v)));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (userId != null) {
      data['user_id'] = userId!.toJson();
    }
    data['total_favorites'] = totalFavorites;
    if (favorites != null) {
      data['favorites'] = favorites!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UserId {
  int? id;
  String? name;
  String? email;
  String? phone;
  int? commission;
  int? isActive;
  String? type;
  // Removed all the Null properties

  UserId({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.commission,
    this.isActive,
    this.type,
  });

  UserId.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
    commission = json['commission'];
    isActive = json['is_active'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['name'] = name;
    data['email'] = email;
    data['phone'] = phone;
    data['commission'] = commission;
    data['is_active'] = isActive;
    data['type'] = type;
    return data;
  }
}

class Favorites {
  int? id;
  int? userId;
  int? bikeId;
  String? createdAt;
  String? updatedAt;
  Bike? bike;

  Favorites({this.id, this.userId, this.bikeId, this.createdAt, this.updatedAt, this.bike});

  Favorites.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    bikeId = json['bike_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    bike = json['bike'] != null ? Bike.fromJson(json['bike']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['user_id'] = userId;
    data['bike_id'] = bikeId;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (bike != null) {
      data['bike'] = bike!.toJson();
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

  Bike({
    this.id,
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
    this.updatedAt,
  });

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
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['car_name'] = carName;
    data['car_model'] = carModel;
    data['car_type'] = carType;
    data['sit_number'] = sitNumber;
    data['car_color'] = carColor;
    data['car_buy_date'] = carBuyDate;
    data['car_details'] = carDetails;
    data['car_number'] = carNumber;
    data['rent_price'] = rentPrice;
    data['car_owner_name'] = carOwnerName;
    data['owner_id'] = ownerId;
    data['rentor_id'] = rentorId;
    data['car_pic'] = carPic;
    data['rent_status'] = rentStatus;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Roles {
  int? id;
  String? name;
  String? guardName;
  String? createdAt;
  String? updatedAt;
  Pivot? pivot;

  Roles({this.id, this.name, this.guardName, this.createdAt, this.updatedAt, this.pivot});

  Roles.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    guardName = json['guard_name'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    pivot = json['pivot'] != null ? Pivot.fromJson(json['pivot']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['name'] = name;
    data['guard_name'] = guardName;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (pivot != null) {
      data['pivot'] = pivot!.toJson();
    }
    return data;
  }
}

class Pivot {
  int? modelId;
  int? roleId;
  String? modelType;

  Pivot({this.modelId, this.roleId, this.modelType});

  Pivot.fromJson(Map<String, dynamic> json) {
    modelId = json['model_id'];
    roleId = json['role_id'];
    modelType = json['model_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['model_id'] = modelId;
    data['role_id'] = roleId;
    data['model_type'] = modelType;
    return data;
  }
}
