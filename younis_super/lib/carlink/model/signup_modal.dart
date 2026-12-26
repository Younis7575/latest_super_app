// To parse this JSON data, do
//
//     final signUp = signUpFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

SignUp signUpFromJson(String str) => SignUp.fromJson(Safe.map(json.decode(str)));

String signUpToJson(SignUp data) => json.encode(data.toJson());

class SignUp {
  UserLogin userLogin;
  String currency;
  String responseCode;
  String result;
  String responseMsg;

  SignUp({
    required this.userLogin,
    required this.currency,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory SignUp.fromJson(Map<String, dynamic> json) => SignUp(
    userLogin: UserLogin.fromJson(Safe.map(json["UserLogin"])),
    currency: Safe.str(json["currency"]),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "UserLogin": userLogin.toJson(),
    "currency": currency,
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class UserLogin {
  String id;
  String name;
  String mobile;
  String password;
  DateTime rdate;
  String status;
  String ccode;
  String code;
  dynamic refercode;
  String wallet;
  String email;

  UserLogin({
    required this.id,
    required this.name,
    required this.mobile,
    required this.password,
    required this.rdate,
    required this.status,
    required this.ccode,
    required this.code,
    required this.refercode,
    required this.wallet,
    required this.email,
  });

  factory UserLogin.fromJson(Map<String, dynamic> json) => UserLogin(
    id: Safe.str(json["id"]),
    name: Safe.str(json["name"]),
    mobile: Safe.str(json["mobile"]),
    password: Safe.str(json["password"]),
    rdate: Safe.date(Safe.str(json["rdate"])),
    status: Safe.str(json["status"]),
    ccode: Safe.str(json["ccode"]),
    code: Safe.str(json["code"]),
    refercode: json["refercode"],
    wallet: Safe.str(json["wallet"]),
    email: Safe.str(json["email"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "mobile": mobile,
    "password": password,
    "rdate": rdate.toIso8601String(),
    "status": status,
    "ccode": ccode,
    "code": code,
    "refercode": refercode,
    "wallet": wallet,
    "email": email,
  };
}
