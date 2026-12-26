import 'package:fuodz/utils/safe.dart';
class Bank_Transfer_Model {
  List<Data>? data;

  Bank_Transfer_Model({this.data});

  Bank_Transfer_Model.fromJson(Map<String, dynamic> json) {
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
  String? senderId;
  String? reciverId;
  String? isCredit;
  String? isDebit;
  String? status;
  String? createdAt;
  String? updatedAt;

  Data(
      {this.id,
      this.senderId,
      this.reciverId,
      this.isCredit,
      this.isDebit,
      this.status,
      this.createdAt,
      this.updatedAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    senderId = json['sender_id'];
    reciverId = json['reciver_id'];
    isCredit = json['is_credit'];
    isDebit = json['is_debit'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['sender_id'] = this.senderId;
    data['reciver_id'] = this.reciverId;
    data['is_credit'] = this.isCredit;
    data['is_debit'] = this.isDebit;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
