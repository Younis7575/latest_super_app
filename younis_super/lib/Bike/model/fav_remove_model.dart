class FavOrRemoveModel {
  String? message;
  Favorite? favorite;

  FavOrRemoveModel({this.message, this.favorite});

  FavOrRemoveModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    favorite = json['favorite'] != null
        ? new Favorite.fromJson(json['favorite'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['message'] = this.message;
    if (this.favorite != null) {
      data['favorite'] = this.favorite!.toJson();
    }
    return data;
  }
}

class Favorite {
  String? userId;
  String? bikeId;
  String? updatedAt;
  String? createdAt;
  int? id;

  Favorite({this.userId, this.bikeId, this.updatedAt, this.createdAt, this.id});

  Favorite.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    bikeId = json['bike_id'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['user_id'] = this.userId;
    data['bike_id'] = this.bikeId;
    data['updated_at'] = this.updatedAt;
    data['created_at'] = this.createdAt;
    data['id'] = this.id;
    return data;
  }
}
