import 'package:fuodz/utils/safe.dart';
class GetPostCommentModel {
  String? message;
  List<Data>? data;

  GetPostCommentModel({this.message, this.data});

  GetPostCommentModel.fromJson(Map<String, dynamic> json) {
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
  int? postId;
  int? level;
  int? parentId;
  int? userId;
  int? type;
  String? comment;
  Null? filename;
  int? status;
  String? createdAt;
  String? updatedAt;
  Null? deletedAt;

  Data(
      {this.id,
        this.postId,
        this.level,
        this.parentId,
        this.userId,
        this.type,
        this.comment,
        this.filename,
        this.status,
        this.createdAt,
        this.updatedAt,
        this.deletedAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    postId = json['post_id'];
    level = json['level'];
    parentId = json['parent_id'];
    userId = json['user_id'];
    type = json['type'];
    comment = json['comment'];
    filename = json['filename'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['post_id'] = this.postId;
    data['level'] = this.level;
    data['parent_id'] = this.parentId;
    data['user_id'] = this.userId;
    data['type'] = this.type;
    data['comment'] = this.comment;
    data['filename'] = this.filename;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    return data;
  }
}
