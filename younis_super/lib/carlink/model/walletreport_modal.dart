// To parse this JSON data, do
//
//     final walletReport = walletReportFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

WalletReport walletReportFromJson(String str) => WalletReport.fromJson(Safe.map(json.decode(str)));

String walletReportToJson(WalletReport data) => json.encode(data.toJson());

class WalletReport {
  List<Walletitem> walletitem;
  String wallet;
  String responseCode;
  String result;
  String responseMsg;

  WalletReport({
    required this.walletitem,
    required this.wallet,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory WalletReport.fromJson(Map<String, dynamic> json) => WalletReport(
    walletitem: List<Walletitem>.from(Safe.list(json["Walletitem"]).map((x) => Walletitem.fromJson(Safe.map(x)))),
    wallet: Safe.str(json["wallet"]),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "Walletitem": List<dynamic>.from(walletitem.map((x) => x.toJson())),
    "wallet": wallet,
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class Walletitem {
  String message;
  String status;
  String amt;

  Walletitem({
    required this.message,
    required this.status,
    required this.amt,
  });

  factory Walletitem.fromJson(Map<String, dynamic> json) => Walletitem(
    message: Safe.str(json["message"]),
    status: Safe.str(json["status"]),
    amt: Safe.str(json["amt"]),
  );

  Map<String, dynamic> toJson() => {
    "message": message,
    "status": status,
    "amt": amt,
  };
}
