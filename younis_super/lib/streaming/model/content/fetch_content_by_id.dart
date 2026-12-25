import 'package:fuodz/streaming/model/content/fetch_home_page.dart';

class FetchContentById {
  FetchContentById({
    bool? status,
    String? message,
    Content? data,
  }) {
    _status = status;
    _message = message;
    _data = data;
  }

  FetchContentById.fromJson(dynamic json) {
    _status = json['status'];
    _message = json['message'];
    _data = json['data'] != null ? Content.fromJson(json['data']) : null;
  }
  bool? _status;
  String? _message;
  Content? _data;

  bool? get status => _status;
  String? get message => _message;
  Content? get data => _data;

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
