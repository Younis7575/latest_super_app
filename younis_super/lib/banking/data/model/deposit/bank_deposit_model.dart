import 'package:fuodz/utils/safe.dart';
class BankDepositeModel {
  List<Data>? data;

  BankDepositeModel({this.data});

  BankDepositeModel.fromJson(Map<String, dynamic> json) {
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
  String? finalAmo;
  String? status;
  Null? adminFeedback;
  String? createdAt;
  String? updatedAt;
  Null? deletedAt;

  Data(
      {this.id,
      this.userId,
      this.paymentMethod,
      this.amount,
      this.finalAmo,
      this.status,
      this.adminFeedback,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['user_id'].toString();
    paymentMethod = json['payment_method'].toString();
    amount = json['amount'].toString();
    finalAmo = json['final_amo'].toString();
    status = json['status'].toString();
    adminFeedback = json['admin_feedback'];
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_id'] = this.userId;
    data['payment_method'] = this.paymentMethod;
    data['amount'] = this.amount;
    data['final_amo'] = this.finalAmo;
    data['status'] = this.status;
    data['admin_feedback'] = this.adminFeedback;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['deleted_at'] = this.deletedAt;
    return data;
  }
}
