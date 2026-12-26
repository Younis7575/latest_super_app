// To parse this JSON data, do
//
//     final policyPage = policyPageFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

PolicyPage policyPageFromJson(String str) => PolicyPage.fromJson(Safe.map(json.decode(str)));

String policyPageToJson(PolicyPage data) => json.encode(data.toJson());

class PolicyPage {
  List<Pagelist> pagelist;
  String responseCode;
  String result;
  String responseMsg;

  PolicyPage({
    required this.pagelist,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory PolicyPage.fromJson(Map<String, dynamic> json) => PolicyPage(
    pagelist: List<Pagelist>.from(Safe.list(json["pagelist"]).map((x) => Pagelist.fromJson(Safe.map(x)))),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "pagelist": List<dynamic>.from(pagelist.map((x) => x.toJson())),
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class Pagelist {
  String title;
  String description;

  Pagelist({
    required this.title,
    required this.description,
  });

  factory Pagelist.fromJson(Map<String, dynamic> json) => Pagelist(
    title: Safe.str(json["title"]),
    description: Safe.str(json["description"]),
  );

  Map<String, dynamic> toJson() => {
    "title": title,
    "description": description,
  };
}
