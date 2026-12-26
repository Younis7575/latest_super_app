import 'package:fuodz/utils/safe.dart';

class AutomaticPaymentStripeGatewayModel {
  AutomaticPaymentStripeGatewayModel({
  required  this.message,
  required  this.data,
  });

  Message message;
  Data data;

  factory AutomaticPaymentStripeGatewayModel.fromJson(
          Map<String, dynamic> json) =>
      AutomaticPaymentStripeGatewayModel(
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
  required  this.gatewayType,
  required  this.paymentType,
  required  this.gatewayCurrencyName,
  required  this.alias,
  required  this.identify,
  required  this.inputFields,
  required  this.paymentInformations,
  required  this.url,
  required  this.method,
  });

  String gatewayType;
  String paymentType;
  String gatewayCurrencyName;
  String alias;
  String identify;
  List<InputField> inputFields;
  PaymentInformations paymentInformations;
  String url;
  String method;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        gatewayType: Safe.str(json["gateway_type"]),
        paymentType: Safe.str(json["payment_type"]),
        gatewayCurrencyName: Safe.str(json["gateway_currency_name"]),
        alias: Safe.str(json["alias"]),
        identify: Safe.str(json["identify"]),
        inputFields: List<InputField>.from(
            Safe.list(json["input_fields"]).map((x) => InputField.fromJson(Safe.map(x)))),
        paymentInformations:
            PaymentInformations.fromJson(Safe.map(json["payment_informations"])),
        url: Safe.str(json["url"]),
        method: Safe.str(json["method"]),
      );

  Map<String, dynamic> toJson() => {
        "gateway_type": gatewayType,
        "payment_type": paymentType,
        "gateway_currency_name": gatewayCurrencyName,
        "alias": alias,
        "identify": identify,
        "input_fields": List<dynamic>.from(inputFields.map((x) => x.toJson())),
        "payment_informations": paymentInformations.toJson(),
        "url": url,
        "method": method,
      };
}

class InputField {
  InputField({
  required  this.fieldName,
  required  this.labelName,
  });

  String fieldName;
  String labelName;

  factory InputField.fromJson(Map<String, dynamic> json) => InputField(
        fieldName: Safe.str(json["field_name"]),
        labelName: Safe.str(json["label_name"]),
      );

  Map<String, dynamic> toJson() => {
        "field_name": fieldName,
        "label_name": labelName,
      };
}

class PaymentInformations {
  PaymentInformations({
  required  this.trx,
  required  this.gatewayCurrencyName,
  required  this.requestAmount,
  required  this.exchangeRate,
  required  this.totalCharge,
  required  this.willGet,
  required  this.payableAmount,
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
