import 'package:fuodz/utils/safe.dart';
class CategoryModel {
  List<Data>? data;

  CategoryModel({this.data});

  CategoryModel.fromJson(Map<String, dynamic> json) {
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
  String? id;
  String? name;
  String? isActive;
  String? vendorTypeId;
  String? mainSlug;
  String? color;
  String? contentCount;
  String? inOrder;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  String? formattedDateTime;
  String? formattedDate;
  String? formattedUpdatedDate;
  String? photo;
  //VendorType? vendorType;

  Data({
    this.id,
    this.name,
    this.isActive,
    this.vendorTypeId,
    this.mainSlug,
    this.color,
    this.contentCount,
    this.inOrder,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.formattedDateTime,
    this.formattedDate,
    this.formattedUpdatedDate,
    this.photo,
    //this.vendorType
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'].toString();
    name = json['name'];
    isActive = json['is_active'].toString();
    vendorTypeId = json['vendor_type_id'].toString();
    mainSlug = json['main_slug'];
    color = json['color'];
    contentCount = json['content_count'];
    inOrder = json['in_order'].toString();
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    formattedDateTime = json['formatted_date_time'];
    formattedDate = json['formatted_date'];
    formattedUpdatedDate = json['formatted_updated_date'];
    photo = json['photo'];
    // vendorType = json['vendor_type'] != null
    //     ? new VendorType.fromJson(json['vendor_type'])
    //     : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['is_active'] = this.isActive.toString();
    data['vendor_type_id'] = this.vendorTypeId.toString();
    data['main_slug'] = this.mainSlug;
    data['color'] = this.color;
    data['content_count'] = this.contentCount;
    data['in_order'] = this.inOrder.toString();
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    data['formatted_date_time'] = this.formattedDateTime;
    data['formatted_date'] = this.formattedDate;
    data['formatted_updated_date'] = this.formattedUpdatedDate;
    data['photo'] = this.photo;
    // if (this.vendorType != null) {
    //   data['vendor_type'] = this.vendorType!.toJson();
    // }
    return data;
  }
}

class VendorType {
  int? id;
  String? name;
  String? color;
  String? description;
  String? slug;
  int? isActive;
  String? inOrder;
  String? createdAt;
  String? updatedAt;
  String? deletedAt;
  String? formattedDate;
  String? logo;
  String? websiteHeader;
  int? hasBanners;

  VendorType(
      {this.id,
      this.name,
      this.color,
      this.description,
      this.slug,
      this.isActive,
      this.inOrder,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.formattedDate,
      this.logo,
      this.websiteHeader,
      this.hasBanners});

  VendorType.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    color = json['color'];
    description = json['description'];
    slug = json['slug'];
    isActive = Safe.integerOrNull(json['is_active']);
    inOrder = json['in_order'].toString();
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    formattedDate = json['formatted_date'];
    logo = json['logo'];
    websiteHeader = json['website_header'];
    hasBanners = json['has_banners'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['color'] = this.color;
    data['description'] = this.description;
    data['slug'] = this.slug;
    data['is_active'] = this.isActive;
    data['in_order'] = this.inOrder;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    data['formatted_date'] = this.formattedDate;
    data['logo'] = this.logo;
    data['website_header'] = this.websiteHeader;
    data['has_banners'] = this.hasBanners;
    return data;
  }
}
