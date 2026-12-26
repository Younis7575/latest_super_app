import 'package:fuodz/utils/safe.dart';
class FetchHomePage {
  FetchHomePage({
    bool? status,
    String? message,
    List<Content>? featured,
    List<Category>? category,
    List<Content>? topPickup,
  }) {
    _status = status;
    _message = message;
    _featured = featured;
    _category = category;
    _topPickup = topPickup;
  }

  FetchHomePage.fromJson(dynamic json) {
    _status = json['status'];
    _message = json['message'];
    if (json['featured'] != null) {
      _featured = [];
      json['featured'].forEach((v) {
        _featured?.add(Content.fromJson(Safe.map(v)));
      });
    }
    if (json['category'] != null) {
      _category = [];
      json['category'].forEach((v) {
        _category?.add(Category.fromJson(Safe.map(v)));
      });
    }
    if (json['topPickup'] != null) {
      _topPickup = [];
      json['topPickup'].forEach((v) {
        _topPickup?.add(Content.fromJson(Safe.map(v)));
      });
    }
  }
  bool? _status;
  String? _message;
  List<Content>? _featured;
  List<Category>? _category;
  List<Content>? _topPickup;

  bool? get status => _status;
  String? get message => _message;
  List<Content>? get featured => _featured;
  List<Category>? get category => _category;
  List<Content>? get topPickup => _topPickup;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = _status;
    map['message'] = _message;
    if (_featured != null) {
      map['featured'] = _featured?.map((v) => v.toJson()).toList();
    }
    if (_category != null) {
      map['category'] = _category?.map((v) => v.toJson()).toList();
    }
    if (_topPickup != null) {
      map['topPickup'] = _topPickup?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class Category {
  Category({
    int? id,
    String? image,
    String? title,
    String? description,
    int? totalContentCount,
    String? createdAt,
    String? updatedAt,
  }) {
    _id = id;
    _image = image;
    _title = title;
    _description = description;
    _totalContentCount = totalContentCount;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  Category.fromJson(dynamic json) {
    _id = json['id'];
    _image = json['image'];
    _title = json['title'];
    _description = json['description'];
    _totalContentCount =
        Safe.integerOrNull((json['total_content_count'] ?? 0).toString());
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
  }
  int? _id;
  String? _image;
  String? _title;
  String? _description;
  int? _totalContentCount;
  String? _createdAt;
  String? _updatedAt;

  int? get id => _id;
  String? get image => _image;
  String? get title => _title;
  String? get description => _description;
  int? get totalContentCount => _totalContentCount;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['image'] = _image;
    map['title'] = _title;
    map['description'] = _description;
    map['total_content_count'] = _totalContentCount;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    return map;
  }
}

class Content {
  Content({
    int? id,
    int? contentType,
    String? title,
    String? description,
    String? categoryIds,
    String? duration,
    String? poster,
    int? sourceType,
    String? sourceUrl,
    int? isFeatured,
    int? isPremium,
    int? topPickup,
    int? isActive,
    int? viewsCount,
    String? createdAt,
    String? updatedAt,
    List<Category>? categories,
    List<Season>? seasons,
  }) {
    _id = id;
    _contentType = contentType;
    _title = title;
    _description = description;
    _categoryIds = categoryIds;
    _duration = duration;
    _poster = poster;
    _sourceType = sourceType;
    _sourceUrl = sourceUrl;
    _isFeatured = isFeatured;
    _isPremium = isPremium;
    _topPickup = topPickup;
    _isActive = isActive;
    _viewsCount = viewsCount;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _categories = categories;
    _seasons = seasons;
  }

  Content.fromJson(dynamic json) {
    _id = json['id'];
    _contentType = Safe.integerOrNull(json['content_type'].toString());
    _title = json['title'];
    _description = json['description'];
    _categoryIds = json['category_ids'];
    _duration = json['duration'];
    _poster = json['poster'];
    _sourceType = Safe.integerOrNull((json['source_type'] ?? 0).toString());
    _sourceUrl = json['source_url'];
    _isFeatured = Safe.integerOrNull(json['is_featured'].toString());
    _isPremium = Safe.integerOrNull(json['is_premium'].toString());
    _topPickup = Safe.integerOrNull(json['top_pickup'].toString());
    _isActive = Safe.integerOrNull(json['is_active'].toString());
    _viewsCount = Safe.integerOrNull(json['views_count'].toString());
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
    if (json['categories'] != null) {
      _categories = [];
      json['categories'].forEach((v) {
        _categories?.add(Category.fromJson(Safe.map(v)));
      });
    }
    if (json['seasons'] != null) {
      _seasons = [];
      json['seasons'].forEach((v) {
        _seasons?.add(Season.fromJson(Safe.map(v)));
      });
    }
  }
  int? _id;
  int? _contentType;
  String? _title;
  String? _description;
  String? _categoryIds;
  String? _duration;
  String? _poster;
  int? _sourceType;
  String? _sourceUrl;
  int? _isFeatured;
  int? _isPremium;
  int? _topPickup;
  int? _isActive;
  int? _viewsCount;
  String? _createdAt;
  String? _updatedAt;
  List<Category>? _categories;
  List<Season>? _seasons;

  int? get id => _id;
  int? get contentType => _contentType;
  String? get title => _title;
  String? get description => _description;
  String? get categoryIds => _categoryIds;
  String? get duration => _duration;
  String? get poster => _poster;
  int? get sourceType => _sourceType;
  String? get sourceUrl => _sourceUrl;
  int? get isFeatured => _isFeatured;
  int? get isPremium => _isPremium;
  int? get topPickup => _topPickup;
  int? get isActive => _isActive;
  int? get viewsCount => _viewsCount;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  List<Category>? get categories => _categories;
  List<Season>? get seasons => _seasons;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['content_type'] = _contentType;
    map['title'] = _title;
    map['description'] = _description;
    map['category_ids'] = _categoryIds;
    map['duration'] = _duration;
    map['poster'] = _poster;
    map['source_type'] = _sourceType;
    map['source_url'] = _sourceUrl;
    map['is_featured'] = _isFeatured;
    map['is_premium'] = _isPremium;
    map['top_pickup'] = _topPickup;
    map['is_active'] = _isActive;
    map['views_count'] = _viewsCount;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    if (_categories != null) {
      map['categories'] = _categories?.map((v) => v.toJson()).toList();
    }
    if (_seasons != null) {
      map['seasons'] = _seasons?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class Season {
  Season({
    int? id,
    int? contentId,
    String? title,
    String? createdAt,
    String? updatedAt,
    List<Episode>? episodes,
  }) {
    _id = id;
    _contentId = contentId;
    _title = title;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _episodes = episodes;
  }

  Season.fromJson(dynamic json) {
    _id = Safe.integerOrNull(json['id'].toString());
    _contentId = Safe.integerOrNull(json['content_id'].toString());
    _title = json['title'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
    if (json['episodes'] != null) {
      _episodes = [];
      json['episodes'].forEach((v) {
        _episodes?.add(Episode.fromJson(Safe.map(v)));
      });
    }
  }
  int? _id;
  int? _contentId;
  String? _title;
  String? _createdAt;
  String? _updatedAt;
  List<Episode>? _episodes;

  int? get id => _id;
  int? get contentId => _contentId;
  String? get title => _title;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  List<Episode>? get episodes => _episodes;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['content_id'] = _contentId;
    map['title'] = _title;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    if (_episodes != null) {
      map['episodes'] = _episodes?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}

class Episode {
  Episode({
    int? id,
    int? seasonId,
    int? episodeNumber,
    String? title,
    String? description,
    String? duration,
    String? episodeThumbnail,
    int? sourceType,
    String? sourceUrl,
    int? viewsCount,
    String? createdAt,
    String? updatedAt,
  }) {
    _id = id;
    _seasonId = seasonId;
    _episodeNumber = episodeNumber;
    _title = title;
    _description = description;
    _duration = duration;
    _episodeThumbnail = episodeThumbnail;
    _sourceType = sourceType;
    _sourceUrl = sourceUrl;
    _viewsCount = viewsCount;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  Episode.fromJson(dynamic json) {
    _id = Safe.integerOrNull(json['id'].toString());
    _seasonId = Safe.integerOrNull(json['season_id'].toString());
    _episodeNumber = Safe.integerOrNull(json['episode_number'].toString());
    _title = json['title'];
    _description = json['description'];
    _duration = json['duration'];
    _episodeThumbnail = json['episode_thumbnail'];
    _sourceType = Safe.integerOrNull(json['source_type'].toString());
    _sourceUrl = json['source_url'];
    _viewsCount = Safe.integerOrNull(json['views_count'].toString());
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
  }
  int? _id;
  int? _seasonId;
  int? _episodeNumber;
  String? _title;
  String? _description;
  String? _duration;
  String? _episodeThumbnail;
  int? _sourceType;
  String? _sourceUrl;
  int? _viewsCount;
  String? _createdAt;
  String? _updatedAt;

  int? get id => _id;
  int? get seasonId => _seasonId;
  int? get episodeNumber => _episodeNumber;
  String? get title => _title;
  String? get description => _description;
  String? get duration => _duration;
  String? get episodeThumbnail => _episodeThumbnail;
  int? get sourceType => _sourceType;
  String? get sourceUrl => _sourceUrl;
  int? get viewsCount => _viewsCount;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['season_id'] = _seasonId;
    map['episode_number'] = _episodeNumber;
    map['title'] = _title;
    map['description'] = _description;
    map['duration'] = _duration;
    map['episode_thumbnail'] = _episodeThumbnail;
    map['source_type'] = _sourceType;
    map['source_url'] = _sourceUrl;
    map['views_count'] = _viewsCount;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    return map;
  }
}
