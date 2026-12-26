import 'package:fuodz/utils/safe.dart';
import 'package:flutter/material.dart';

class BankWithdrawModel {
  List<Data>? data;

  BankWithdrawModel({this.data});

  BankWithdrawModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(new Data.fromJson(Safe.map(v)));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  int? id;
  String? userId;
  String? paymentMethod;
  String? amount;
  String? finalAmount;
  Null? withdrawInformation;
  String? status;
  Null? adminFeedback;
  String? createdAt;
  String? updatedAt;
  Null? deletedAt;
  String? reason;

  Data({
    this.id,
    this.userId,
    this.paymentMethod,
    this.amount,
    this.finalAmount,
    this.withdrawInformation,
    this.status,
    this.adminFeedback,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.reason = "Default_Option",
  });

  Data.fromJson(Map<String, dynamic> json) {
    reason = json['Default_Option'].toString();
    id = json['id'];
    userId = json['user_id'].toString();
    paymentMethod = json['payment_method'].toString();
    amount = json['amount'].toString();
    finalAmount = json['final_amount'].toString();
    withdrawInformation = json['withdraw_information'];
    status = json['status'].toString();
    adminFeedback = json['admin_feedback'];
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['Default_Option'] = this.reason;
    data['user_id'] = this.userId;
    data['payment_method'] = this.paymentMethod;
    data['amount'] = this.amount;
    data['final_amount'] = this.finalAmount;
    data['withdraw_information'] = this.withdrawInformation;
    data['status'] = this.status;
    data['admin_feedback'] = this.adminFeedback;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    data['reason'] = this.reason;
    return data;
  }
}
