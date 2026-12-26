import 'package:fuodz/utils/safe.dart';


class TicketMoviesModel {
  List<Data>? data;

  TicketMoviesModel({this.data});

  factory TicketMoviesModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      var dataList = json['data'] as List;
      List<Data> dataItems =
          dataList.map((item) => Data.fromJson(Safe.map(item))).toList();
      return TicketMoviesModel(data: dataItems);
    } else {
      return TicketMoviesModel();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  int? id;
  String? details;
  String? duration;
  String? image;
  String? name;
  int? categoriesId; // Changed to int
  int? room; // Changed to int
  String? status;
  String? mStatus;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;

  Data(
      {this.id,
      this.details,
      this.duration,
      this.image,
      this.name,
      this.categoriesId,
      this.room,
      this.status,
      this.mStatus,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['id'],
      details: json['details'],
      duration: json['duration'],
      image: json['image'],
      name: json['name'],
      categoriesId: json['categories_id'], // Ensure it's an int
      room: json['room'], // Ensure it's an int
      status: json['status'],
      mStatus: json['m_status'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      deletedAt: json['deleted_at'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['details'] = this.details;
    data['duration'] = this.duration;
    data['image'] = this.image;
    data['name'] = this.name;
    data['categories_id'] = this.categoriesId;
    data['room'] = this.room;
    data['status'] = this.status;
    data['m_status'] = this.mStatus;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    return data;
  }
}
