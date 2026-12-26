import 'package:fuodz/utils/safe.dart';
class FeesSettings {
  FeesSettings({
    required this.razorpayStatus,
    required this.razorpaySecretKey,
    required this.razorpayApiKey,
    required this.stripeStatus,
    required this.stripePublishableKey,
    required this.stripeWebhookSecret,
    required this.stripeSecretKey,
    required this.currencyCode,
    required this.currencySymbol,
  });

  late final String razorpayStatus;
  late final String razorpaySecretKey;
  late final String? razorpayApiKey;

  late final String stripeStatus;
  late final String stripePublishableKey;
  late final String stripeWebhookSecret;
  late final String stripeSecretKey;

  late final String currencyCode;
  late final String currencySymbol;

  FeesSettings.fromJson(Map<String, dynamic> json) {
    currencyCode = Safe.str(json['currency_code'] ?? "");
    currencySymbol = Safe.str(json['currency_symbol'] ?? "");
    razorpayStatus = Safe.str(json['razorpay_status'] ?? "0");
    stripeStatus = Safe.str(json['stripe_status'] ?? "0");
    razorpaySecretKey = Safe.str(json['razorpay_secret_key'] ?? "");
    razorpayApiKey = json['razorpay_api_key'] ?? "";
    stripePublishableKey = Safe.str(json['stripe_publishable_key'] ?? "");
    stripeWebhookSecret = Safe.str(json['stripe_webhook_secret'] ?? "");
    stripeSecretKey = Safe.str(json['stripe_secret_key'] ?? "");
  }
}
