// To parse this JSON data, do
//
//     final walletUpModal = walletUpModalFromJson(jsonString);

// ignore_for_file: file_names

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

WalletUpModal walletUpModalFromJson(String str) => WalletUpModal.fromJson(Safe.map(json.decode(str)));

String walletUpModalToJson(WalletUpModal data) => json.encode(data.toJson());

class WalletUpModal {
  String wallet;
  String responseCode;
  String result;
  String responseMsg;

  WalletUpModal({
    required this.wallet,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory WalletUpModal.fromJson(Map<String, dynamic> json) => WalletUpModal(
    wallet: Safe.str(json["wallet"]),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "wallet": wallet,
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}
