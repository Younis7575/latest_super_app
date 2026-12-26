import 'package:fuodz/utils/safe.dart';
class ManualDonationGatewayModel {
  ManualDonationGatewayModel({
    required this.message,
    required this.data,
  });

  Message message;
  Data data;

  factory ManualDonationGatewayModel.fromJson(Map<String, dynamic> json) =>
      ManualDonationGatewayModel(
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
    required this.details,
    required this.inputFields,
    required this.paymentInformations,
    required this.url,
    required this.method,
  });

  String gatewayType;
  String paymentType;
  String gatewayCurrencyName;
  String alias;
  String identify;
  String details;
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
        details: Safe.str(json["details"]),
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
        "details": details,
        "input_fields": List<dynamic>.from(inputFields.map((x) => x.toJson())),
        "payment_informations": paymentInformations.toJson(),
        "url": url,
        "method": method,
      };
}

class InputField {
  InputField({
    required this.type,
    required this.label,
    required this.name,
    required this.required,
    required this.validation,
  });

  String type;
  String label;
  String name;
  bool required;
  Validation validation;

  factory InputField.fromJson(Map<String, dynamic> json) => InputField(
        type: Safe.str(json["type"]),
        label: Safe.str(json["label"]),
        name: Safe.str(json["name"]),
        required: Safe.flag(json["required"]),
        validation: Validation.fromJson(Safe.map(json["validation"])),
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "label": label,
        "name": name,
        "required": required,
        "validation": validation.toJson(),
      };
}

class Validation {
  Validation({
    required this.max,
    required this.mimes,
    required this.min,
    required this.options,
    required this.required,
  });

  dynamic max;
  List<dynamic> mimes;
  dynamic min;
  List<dynamic> options;
  bool required;

  factory Validation.fromJson(Map<String, dynamic> json) => Validation(
        max: json["max"],
        mimes: List<dynamic>.from(Safe.list(json["mimes"]).map((x) => x)),
        min: json["min"],
        options: List<dynamic>.from(Safe.list(json["options"]).map((x) => x)),
        required: Safe.flag(json["required"]),
      );

  Map<String, dynamic> toJson() => {
        "max": max,
        "mimes": List<dynamic>.from(mimes.map((x) => x)),
        "min": min,
        "options": List<dynamic>.from(options.map((x) => x)),
        "required": required,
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
