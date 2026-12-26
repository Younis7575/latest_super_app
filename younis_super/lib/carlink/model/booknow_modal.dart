// To parse this JSON data, do
//
//     final bookNowModal = bookNowModalFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

BookNowModal bookNowModalFromJson(String str) => BookNowModal.fromJson(Safe.map(json.decode(str)));

String bookNowModalToJson(BookNowModal data) => json.encode(data.toJson());

class BookNowModal {
  String responseCode;
  String result;
  String responseMsg;

  BookNowModal({
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory BookNowModal.fromJson(Map<String, dynamic> json) => BookNowModal(
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}
