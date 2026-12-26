// To parse this JSON data, do
//
//     final adminData = adminDataFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

AdminData adminDataFromJson(String str) => AdminData.fromJson(Safe.map(json.decode(str)));

String adminDataToJson(AdminData data) => json.encode(data.toJson());

class AdminData {
  AdminLogin adminLogin;
  String responseCode;
  String result;
  String responseMsg;
  String type;

  AdminData({
    required this.adminLogin,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
    required this.type,
  });

  factory AdminData.fromJson(Map<String, dynamic> json) => AdminData(
    adminLogin: AdminLogin.fromJson(Safe.map(json["AdminLogin"])),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
    type: Safe.str(json["type"]),
  );

  Map<String, dynamic> toJson() => {
    "AdminLogin": adminLogin.toJson(),
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
    "type": type,
  };
}

class AdminLogin {
  String id;
  String username;
  String password;
  String mobile;

  AdminLogin({
    required this.id,
    required this.username,
    required this.password,
    required this.mobile,
  });

  factory AdminLogin.fromJson(Map<String, dynamic> json) => AdminLogin(
    id: Safe.str(json["id"]),
    username: Safe.str(json["username"]),
    password: Safe.str(json["password"]),
    mobile: Safe.str(json["mobile"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "username": username,
    "password": password,
    "mobile": mobile,
  };
}
