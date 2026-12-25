class Setting {
  Setting({
    bool? status,
    String? message,
    AppData? data,
  }) {
    _status = status;
    _message = message;
    _data = data;
  }

  Setting.fromJson(dynamic json) {
    _status = json['status'];
    _message = json['message'];
    _data = json['data'] != null ? AppData.fromJson(json['data']) : null;
  }

  bool? _status;
  String? _message;
  AppData? _data;

  bool? get status => _status;

  String? get message => _message;

  AppData? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = _status;
    map['message'] = _message;
    if (_data != null) {
      map['data'] = _data?.toJson();
    }
    return map;
  }
}

class AppData {
  AppData({
    int? id,
    String? appName,
    String? contactDetail,
    String? aboutUs,
    String? bannerIdAndroid,
    String? bannerIdIos,
    String? interstitialIdAndroid,
    String? interstitialIdIos,
    String? createdAt,
    String? updatedAt,
  }) {
    _id = id;
    _appName = appName;
    _contactDetail = contactDetail;
    _aboutUs = aboutUs;
    _bannerIdAndroid = bannerIdAndroid;
    _bannerIdIos = bannerIdIos;
    _interstitialIdAndroid = interstitialIdAndroid;
    _interstitialIdIos = interstitialIdIos;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
  }

  AppData.fromJson(dynamic json) {
    _id = json['id'];
    _appName = json['app_name'];
    _contactDetail = json['contact_detail'];
    _aboutUs = json['about_us'];
    _bannerIdAndroid = json['banner_id_android'];
    _bannerIdIos = json['banner_id_ios'];
    _interstitialIdAndroid = json['interstitial_id_android'];
    _interstitialIdIos = json['interstitial_id_ios'];
    _createdAt = json['created_at'];
    _updatedAt = json['updated_at'];
  }

  int? _id;
  String? _appName;
  String? _contactDetail;
  String? _aboutUs;
  String? _bannerIdAndroid;
  String? _bannerIdIos;
  String? _interstitialIdAndroid;
  String? _interstitialIdIos;
  String? _createdAt;
  String? _updatedAt;

  int? get id => _id;

  String? get appName => _appName;

  String? get contactDetail => _contactDetail;

  String? get aboutUs => _aboutUs;

  String? get bannerIdAndroid => _bannerIdAndroid;

  String? get bannerIdIos => _bannerIdIos;

  String? get interstitialIdAndroid => _interstitialIdAndroid;

  String? get interstitialIdIos => _interstitialIdIos;

  String? get createdAt => _createdAt;

  String? get updatedAt => _updatedAt;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['id'] = _id;
    map['app_name'] = _appName;
    map['contact_detail'] = _contactDetail;
    map['about_us'] = _aboutUs;
    map['banner_id_android'] = _bannerIdAndroid;
    map['banner_id_ios'] = _bannerIdIos;
    map['interstitial_id_android'] = _interstitialIdAndroid;
    map['interstitial_id_ios'] = _interstitialIdIos;
    map['created_at'] = _createdAt;
    map['updated_at'] = _updatedAt;
    return map;
  }
}
