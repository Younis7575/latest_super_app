import 'package:fuodz/utils/safe.dart';
class HotOrNotModel {
  List<Data>? data;

  HotOrNotModel({this.data});

  HotOrNotModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(Safe.map(v)));
      });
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
  int? userId;
  int? type;
  String? title;
  String? image;
  int? totalView;
  int? totalLike;
  int? totalComment;
  int? totalShare;
  String? status;
  int? hotUnhot;
  String? createdAt;
  int? createdBy;
  String? updatedAt;
  Null? updatedBy;

  Data(
      {this.id,
      this.userId,
      this.type,
      this.title,
      this.image,
      this.totalView,
      this.totalLike,
      this.totalComment,
      this.totalShare,
      this.status,
      this.hotUnhot,
      this.createdAt,
      this.createdBy,
      this.updatedAt,
      this.updatedBy});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'];
    type = json['type'];
    title = json['title'];
    image = json['image'];
    totalView = json['total_view'];
    totalLike = json['total_like'];
    totalComment = json['total_comment'];
    totalShare = json['total_share'];
    status = json['status'];
    hotUnhot = json['hot_unhot'];
    createdAt = json['created_at'];
    createdBy = json['created_by'];
    updatedAt = json['updated_at'];
    updatedBy = json['updated_by'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['type'] = this.type;
    data['title'] = this.title;
    data['image'] = this.image;
    data['total_view'] = this.totalView;
    data['total_like'] = this.totalLike;
    data['total_comment'] = this.totalComment;
    data['total_share'] = this.totalShare;
    data['status'] = this.status;
    data['hot_unhot'] = this.hotUnhot;
    data['created_at'] = this.createdAt;
    data['created_by'] = this.createdBy;
    data['updated_at'] = this.updatedAt;
    data['updated_by'] = this.updatedBy;
    return data;
  }
}
