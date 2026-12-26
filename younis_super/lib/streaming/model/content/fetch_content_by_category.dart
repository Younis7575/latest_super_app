import 'package:fuodz/utils/safe.dart';
import 'package:fuodz/streaming/model/content/fetch_home_page.dart';

class FetchContentByCategory {
  FetchContentByCategory({
    bool? status,
    String? message,
    List<Content>? data,
  }) {
    _status = status;
    _message = message;
    _data = data;
  }

  FetchContentByCategory.fromJson(dynamic json) {
    _status = json['status'];
    _message = json['message'];
    if (json['data'] != null) {
      _data = [];
      json['data'].forEach((v) {
        _data?.add(Content.fromJson(Safe.map(v)));
      });
    }
  }
  bool? _status;
  String? _message;
  List<Content>? _data;

  bool? get status => _status;
  String? get message => _message;
  List<Content>? get data => _data;

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    map['status'] = _status;
    map['message'] = _message;
    if (_data != null) {
      map['data'] = _data?.map((v) => v.toJson()).toList();
    }
    return map;
  }
}
