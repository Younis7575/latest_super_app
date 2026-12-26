import 'package:fuodz/utils/safe.dart';
class APIMetaData {
  int totalCount;
  int pageCount;
  int currentPage;
  int perPage;

  APIMetaData({
    required this.totalCount,
    required this.pageCount,
    required this.currentPage,
    required this.perPage,
  });

  factory APIMetaData.fromJson(Map<String, dynamic> json) =>
      APIMetaData(
        totalCount: Safe.integer(json["totalCount"]) ,
        pageCount: Safe.integer(json["pageCount"]) ,
        currentPage: Safe.integer(json["currentPage"]) ,
        perPage: json["perPage"] = 20,
      );

}
