// To parse this JSON data, do
//
//     final addMoneyInfoModel = addMoneyInfoModelFromJson(jsonString);

import 'package:fuodz/utils/safe.dart';
import 'dart:convert';

AddMoneyInfoModel addMoneyInfoModelFromJson(String str) =>
    AddMoneyInfoModel.fromJson(Safe.map(json.decode(str)));

String addMoneyInfoModelToJson(AddMoneyInfoModel data) =>
    json.encode(data.toJson());

class AddMoneyInfoModel {
  Message message;
  Data data;

  AddMoneyInfoModel({
    required this.message,
    required this.data,
  });

  factory AddMoneyInfoModel.fromJson(Map<String, dynamic> json) =>
      AddMoneyInfoModel(
        message: Message.fromJson(Safe.map(json["message"])),
        data: Data.fromJson(Safe.map(json["data"])),
      );

  Map<String, dynamic> toJson() => {
        "message": message.toJson(),
        "data": data.toJson(),
      };
}

class Data {
  String baseCurr;
  int baseCurrRate;
  String defaultImage;
  String imagePath;
  UserWallet userWallet;
  List<Gateway> gateways;
  List<Transaction> transactions;
  TopHistory topHistory;

  Data({
    required this.baseCurr,
    required this.baseCurrRate,
    required this.defaultImage,
    required this.imagePath,
    required this.userWallet,
    required this.gateways,
    required this.transactions,
    required this.topHistory,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        baseCurr: Safe.str(json["base_curr"]),
        baseCurrRate: Safe.integer(json["base_curr_rate"]),
        defaultImage: Safe.str(json["default_image"]),
        imagePath: Safe.str(json["image_path"]),
        userWallet: UserWallet.fromJson(Safe.map(json["userWallet"])),
        gateways: List<Gateway>.from(
            Safe.list(json["gateways"]).map((x) => Gateway.fromJson(Safe.map(x)))),
        transactions: List<Transaction>.from(
            Safe.list(json["transactions"]).map((x) => Transaction.fromJson(Safe.map(x)))),
        topHistory: TopHistory.fromJson(Safe.map(json["top_history"])),
      );

  Map<String, dynamic> toJson() => {
        "base_curr": baseCurr,
        "base_curr_rate": baseCurrRate,
        "default_image": defaultImage,
        "image_path": imagePath,
        "userWallet": userWallet.toJson(),
        "gateways": List<dynamic>.from(gateways.map((x) => x.toJson())),
        "transactions": List<dynamic>.from(transactions.map((x) => x.toJson())),
        "top_history": topHistory.toJson(),
      };
}

class Gateway {
  int id;
  String image;
  String slug;
  int code;
  String type;
  String alias;
  List<String> supportedCurrencies;
  int status;
  List<Currency> currencies;

  Gateway({
    required this.id,
    required this.image,
    required this.slug,
    required this.code,
    required this.type,
    required this.alias,
    required this.supportedCurrencies,
    required this.status,
    required this.currencies,
  });

  factory Gateway.fromJson(Map<String, dynamic> json) => Gateway(
        id: Safe.integer(json["id"]),
        image: Safe.str(json["image"]),
        slug: Safe.str(json["slug"]),
        code: Safe.integer(json["code"]),
        type: Safe.str(json["type"]),
        alias: Safe.str(json["alias"]),
        supportedCurrencies:
            List<String>.from(Safe.list(json["supported_currencies"]).map((x) => x)),
        status: Safe.integer(json["status"]),
        currencies: List<Currency>.from(
            Safe.list(json["currencies"]).map((x) => Currency.fromJson(Safe.map(x)))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "image": image,
        "slug": slug,
        "code": code,
        "type": type,
        "alias": alias,
        "supported_currencies":
            List<dynamic>.from(supportedCurrencies.map((x) => x)),
        "status": status,
        "currencies": List<dynamic>.from(currencies.map((x) => x.toJson())),
      };
}

class Currency {
  int id;
  int paymentGatewayId;
  String type;
  String name;
  String alias;
  String currencyCode;
  String currencySymbol;
  dynamic image;
  int minLimit;
  int maxLimit;
  int percentCharge;
  int fixedCharge;
  double rate;
  DateTime createdAt;
  dynamic updatedAt;

  Currency({
    required this.id,
    required this.paymentGatewayId,
    required this.type,
    required this.name,
    required this.alias,
    required this.currencyCode,
    required this.currencySymbol,
    this.image,
    required this.minLimit,
    required this.maxLimit,
    required this.percentCharge,
    required this.fixedCharge,
    required this.rate,
    required this.createdAt,
    this.updatedAt,
  });

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
        id: Safe.integer(json["id"]),
        paymentGatewayId: Safe.integer(json["payment_gateway_id"]),
        type: Safe.str(json["type"]),
        name: Safe.str(json["name"]),
        alias: Safe.str(json["alias"]),
        currencyCode: Safe.str(json["currency_code"]),
        currencySymbol: Safe.str(json["currency_symbol"]),
        image: json["image"],
        minLimit: Safe.integer(json["min_limit"]),
        maxLimit: Safe.integer(json["max_limit"]),
        percentCharge: Safe.integer(json["percent_charge"]),
        fixedCharge: Safe.integer(json["fixed_charge"]),
        rate: Safe.dbl(json["rate"]?.toDouble()),
        createdAt: Safe.date(Safe.str(json["created_at"])),
        updatedAt: json["updated_at"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "payment_gateway_id": paymentGatewayId,
        "type": type,
        "name": name,
        "alias": alias,
        "currency_code": currencyCode,
        "currency_symbol": currencySymbol,
        "image": image,
        "min_limit": minLimit,
        "max_limit": maxLimit,
        "percent_charge": percentCharge,
        "fixed_charge": fixedCharge,
        "rate": rate,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt,
      };
}

class TopHistory {
  String balance;
  String allTimeRisede;
  String donationAmount;

  TopHistory({
    required this.balance,
    required this.allTimeRisede,
    required this.donationAmount,
  });

  factory TopHistory.fromJson(Map<String, dynamic> json) => TopHistory(
        balance: Safe.str(json["balance"]),
        allTimeRisede: Safe.str(json["all_time_risede"]),
        donationAmount: Safe.str(json["donation_amount"]),
      );

  Map<String, dynamic> toJson() => {
        "balance": balance,
        "all_time_risede": allTimeRisede,
        "donation_amount": donationAmount,
      };
}

class Transaction {
  int id;
  String trx;
  String gatewayName;
  String transactinType;
  String requestAmount;
  String payable;
  String exchangeRate;
  String totalCharge;
  String currentBalance;
  String status;
  DateTime dateTime;
  StatusInfo statusInfo;
  String rejectionReason;

  Transaction({
    required this.id,
    required this.trx,
    required this.gatewayName,
    required this.transactinType,
    required this.requestAmount,
    required this.payable,
    required this.exchangeRate,
    required this.totalCharge,
    required this.currentBalance,
    required this.status,
    required this.dateTime,
    required this.statusInfo,
    required this.rejectionReason,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: Safe.integer(json["id"]),
        trx: Safe.str(json["trx"]),
        gatewayName: Safe.str(json["gateway_name"]),
        transactinType: Safe.str(json["transactin_type"]),
        requestAmount: Safe.str(json["request_amount"]),
        payable: Safe.str(json["payable"]),
        exchangeRate: Safe.str(json["exchange_rate"]),
        totalCharge: Safe.str(json["total_charge"]),
        currentBalance: Safe.str(json["current_balance"]),
        status: Safe.str(json["status"]),
        dateTime: Safe.date(Safe.str(json["date_time"])),
        statusInfo: StatusInfo.fromJson(Safe.map(json["status_info"])),
        rejectionReason: Safe.str(json["rejection_reason"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "trx": trx,
        "gateway_name": gatewayName,
        "transactin_type": transactinType,
        "request_amount": requestAmount,
        "payable": payable,
        "exchange_rate": exchangeRate,
        "total_charge": totalCharge,
        "current_balance": currentBalance,
        "status": status,
        "date_time": dateTime.toIso8601String(),
        "status_info": statusInfo.toJson(),
        "rejection_reason": rejectionReason,
      };
}

class StatusInfo {
  int success;
  int pending;
  int hold;
  int rejected;

  StatusInfo({
    required this.success,
    required this.pending,
    required this.hold,
    required this.rejected,
  });

  factory StatusInfo.fromJson(Map<String, dynamic> json) => StatusInfo(
        success: Safe.integer(json["success"]),
        pending: Safe.integer(json["pending"]),
        hold: Safe.integer(json["hold"]),
        rejected: Safe.integer(json["rejected"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "pending": pending,
        "hold": hold,
        "rejected": rejected,
      };
}

class UserWallet {
  int balance;
  String currency;

  UserWallet({
    required this.balance,
    required this.currency,
  });

  factory UserWallet.fromJson(Map<String, dynamic> json) => UserWallet(
        balance: Safe.integer(json["balance"]),
        currency: Safe.str(json["currency"]),
      );

  Map<String, dynamic> toJson() => {
        "balance": balance,
        "currency": currency,
      };
}

class Message {
  List<String> success;

  Message({
    required this.success,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        success: List<String>.from(Safe.list(json["success"]).map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
