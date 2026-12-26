import 'package:fuodz/utils/safe.dart';
class AutomaticDonationPaypalGatewayModel {
  AutomaticDonationPaypalGatewayModel({
    required this.message,
    required this.data,
  });

  Message message;
  Data data;

  factory AutomaticDonationPaypalGatewayModel.fromJson(
          Map<String, dynamic> json) =>
      AutomaticDonationPaypalGatewayModel(
        message: Message.fromJson(Safe.map(json["message"])),
        data: Data.fromJson(Safe.map(json["data"])),
      );

  Map<String, dynamic> toJson() => {
        "message": message.toJson(),
        "data": data.toJson(),
      };
}

class Data {
  Data({
    required this.gatewayType,
    required this.paymentType,
    required this.gatewayCurrencyName,
    required this.alias,
    required this.identify,
    required this.paymentInformations,
    required this.url,
    required this.method,
  });

  String gatewayType;
  String paymentType;
  String gatewayCurrencyName;
  String alias;
  String identify;
  PaymentInformations paymentInformations;
  List<Url> url;
  String method;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        gatewayType: Safe.str(json["gateway_type"]),
        paymentType: Safe.str(json["payment_type"]),
        gatewayCurrencyName: Safe.str(json["gateway_currency_name"]),
        alias: Safe.str(json["alias"]),
        identify: Safe.str(json["identify"]),
        paymentInformations:
            PaymentInformations.fromJson(Safe.map(json["payment_informations"])),
        url: List<Url>.from(Safe.list(json["url"]).map((x) => Url.fromJson(Safe.map(x)))),
        method: Safe.str(json["method"]),
      );

  Map<String, dynamic> toJson() => {
        "gateway_type": gatewayType,
        "payment_type": paymentType,
        "gateway_currency_name": gatewayCurrencyName,
        "alias": alias,
        "identify": identify,
        "payment_informations": paymentInformations.toJson(),
        "url": List<dynamic>.from(url.map((x) => x.toJson())),
        "method": method,
      };
}

class PaymentInformations {
  PaymentInformations({
    required this.trx,
    required this.gatewayCurrencyName,
    required this.requestAmount,
    required this.exchangeRate,
    required this.totalCharge,
    required this.willGet,
    required this.payableAmount,
  });

  String trx;
  String gatewayCurrencyName;
  String requestAmount;
  String exchangeRate;
  String totalCharge;
  String willGet;
  String payableAmount;

  factory PaymentInformations.fromJson(Map<String, dynamic> json) =>
      PaymentInformations(
        trx: Safe.str(json["trx"]),
        gatewayCurrencyName: Safe.str(json["gateway_currency_name"]),
        requestAmount: Safe.str(json["request_amount"]),
        exchangeRate: Safe.str(json["exchange_rate"]),
        totalCharge: Safe.str(json["total_charge"]),
        willGet: Safe.str(json["will_get"]),
        payableAmount: Safe.str(json["payable_amount"]),
      );

  Map<String, dynamic> toJson() => {
        "trx": trx,
        "gateway_currency_name": gatewayCurrencyName,
        "request_amount": requestAmount,
        "exchange_rate": exchangeRate,
        "total_charge": totalCharge,
        "will_get": willGet,
        "payable_amount": payableAmount,
      };
}

class Url {
  Url({
    required this.href,
    required this.rel,
    required this.method,
  });

  String href;
  String rel;
  String method;

  factory Url.fromJson(Map<String, dynamic> json) => Url(
        href: Safe.str(json["href"]),
        rel: Safe.str(json["rel"]),
        method: Safe.str(json["method"]),
      );

  Map<String, dynamic> toJson() => {
        "href": href,
        "rel": rel,
        "method": method,
      };
}

class Message {
  Message({
    required this.success,
  });

  List<String> success;

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        success: List<String>.from(Safe.list(json["success"]).map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "success": List<dynamic>.from(success.map((x) => x)),
      };
}
