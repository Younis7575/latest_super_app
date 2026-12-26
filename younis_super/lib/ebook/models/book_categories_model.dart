import 'package:fuodz/utils/safe.dart';
class EBookModel {
  List<Data>? data;

  EBookModel({this.data});

  EBookModel.fromJson(Map<String, dynamic> json) {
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
  String? name;
  String? authorName;
  String? description;
  String? categoryId;
  String? poster;
  String? fileType;
  String? pdf;
  String? url;
  String? publishDate;
  // String? status;
  // String? createdAt;
  // String? updatedAt;
  // Null? deletedAt;

  Data({
    this.id,
    this.name,
    this.authorName,
    this.description,
    this.categoryId,
    this.poster,
    this.fileType,
    this.pdf,
    this.url,
    this.publishDate,
    //this.status,
    // this.createdAt,
    // this.updatedAt,
    // this.deletedAt
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    authorName = json['author_name'];
    description = json['description'];
    categoryId = json['category_id'].toString();
    poster = json['poster'];
    fileType = json['file_type'];
    pdf = json['pdf'];
    url = json['url'];
    publishDate = json['publish_date'];
    //status = json['status'];
    // createdAt = json['created_at'];
    // updatedAt = json['updated_at'];
    // deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['author_name'] = this.authorName;
    data['description'] = this.description;
    data['category_id'] = this.categoryId;
    data['poster'] = this.poster;
    data['file_type'] = this.fileType;
    data['pdf'] = this.pdf;
    data['url'] = this.url;
    data['publish_date'] = this.publishDate;
    // data['status'] = this.status;
    // data['created_at'] = this.createdAt;
    // data['updated_at'] = this.updatedAt;
    // data['deleted_at'] = this.deletedAt;
    return data;
  }
}
