import 'package:fuodz/utils/safe.dart';
class NewsListModel {
  NewsListModel({
    String? pageTitle,
    List<News>? news,
    List<Social>? social,
    bool? success,
  }) {
    _pageTitle = pageTitle;
    _news = news;
    _social = social;
    _success = success;
  }

  NewsListModel.fromJson(dynamic json) {
    _pageTitle = json['page_title'];
    if (json['news'] != null) {
      _news = [];
      json['news'].forEach((v) {
        _news?.add(News.fromJson(Safe.map(v)));
      });
    }
    if (json['social'] != null) {
      _social = [];
      json['social'].forEach((v) {
        _social?.add(Social.fromJson(Safe.map(v)));
      });
    }
    _success = json['success'];
  }
  String? _pageTitle;
  List<News>? _news;
  List<Social>? _social;
  bool? _success;

  String? get pageTitle => _pageTitle;
  List<News>? get news => _news;
  List<Social>? get social => _social;
  bool? get success => _success;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['page_title'] = _pageTitle;
    if (_news != null) {
      map['news'] = _news?.map((v) => v.toJson()).toList();
    }
    if (_social != null) {
      map['social'] = _social?.map((v) => v.toJson()).toList();
    }
    map['success'] = _success;
    return map;
  }
}

class Social {
  Social({
    int? id,
    String? icon,
    String? link,
    String? createdAt,
    String? updatedAt,
  }) {
    _id = id;
    _icon = icon;
    _link = link;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  Social.fromJson(dynamic json) {
    _id = json['id'];
    _icon = json['icon'];
    _link = json['link'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
  }
  int? _id;
  String? _icon;
  String? _link;
  String? _createdAt;
  String? _updatedAt;

  int? get id => _id;
  String? get icon => _icon;
  String? get link => _link;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['icon'] = _icon;
    map['link'] = _link;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    return map;
  }
}

class News {
  News({
    int? id,
    String? image,
    String? title,
    String? slug,
    String? description,
    String? blogCatId,
    String? createdAt,
    String? updatedAt,
    String? imageUrl,
  }) {
    _id = id;
    _image = image;
    _title = title;
    _slug = slug;
    _description = description;
    _blogCatId = blogCatId;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _imageUrl = imageUrl;
  }

  News.fromJson(dynamic json) {
    _id = json['id'];
    _image = json['image'];
    _title = json['title'];
    _slug = json['slug'];
    _description = json['description'];
    _blogCatId = json['blog_cat_id'].toString();
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
    _imageUrl = json['image_url'];
  }
  int? _id;
  String? _image;
  String? _title;
  String? _slug;
  String? _description;
  String? _blogCatId;
  String? _createdAt;
  String? _updatedAt;
  String? _imageUrl;

  int? get id => _id;
  String? get image => _image;
  String? get title => _title;
  String? get slug => _slug;
  String? get description => _description;
  String? get blogCatId => _blogCatId;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get imageUrl => _imageUrl;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['image'] = _image;
    map['title'] = _title;
    map['slug'] = _slug;
    map['description'] = _description;
    map['blog_cat_id'] = _blogCatId;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    map['image_url'] = _imageUrl;
    return map;
  }
}
