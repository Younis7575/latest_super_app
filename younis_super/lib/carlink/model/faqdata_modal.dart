// To parse this JSON data, do
//
//     final faqData = faqDataFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

FaqData faqDataFromJson(String str) => FaqData.fromJson(Safe.map(json.decode(str)));

String faqDataToJson(FaqData data) => json.encode(data.toJson());

class FaqData {
  List<FaqDatum> faqData;
  String responseCode;
  String result;
  String responseMsg;

  FaqData({
    required this.faqData,
    required this.responseCode,
    required this.result,
    required this.responseMsg,
  });

  factory FaqData.fromJson(Map<String, dynamic> json) => FaqData(
    faqData: List<FaqDatum>.from(Safe.list(json["FaqData"]).map((x) => FaqDatum.fromJson(Safe.map(x)))),
    responseCode: Safe.str(json["ResponseCode"]),
    result: Safe.str(json["Result"]),
    responseMsg: Safe.str(json["ResponseMsg"]),
  );

  Map<String, dynamic> toJson() => {
    "FaqData": List<dynamic>.from(faqData.map((x) => x.toJson())),
    "ResponseCode": responseCode,
    "Result": result,
    "ResponseMsg": responseMsg,
  };
}

class FaqDatum {
  String id;
  String question;
  String answer;
  String status;

  FaqDatum({
    required this.id,
    required this.question,
    required this.answer,
    required this.status,
  });

  factory FaqDatum.fromJson(Map<String, dynamic> json) => FaqDatum(
    id: Safe.str(json["id"]),
    question: Safe.str(json["question"]),
    answer: Safe.str(json["answer"]),
    status: Safe.str(json["status"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "question": question,
    "answer": answer,
    "status": status,
  };
}
