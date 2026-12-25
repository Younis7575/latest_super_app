
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:fuodz/constants/api.dart';
import 'package:fuodz/fitness/extensions/extension_util/context_extensions.dart';
import 'package:get/get.dart';

class StripeService {
  // static BuildContext? currContext;
  static String paymentIntentSuccessResponse = "succeeded";

  static initStripe() async {
    // if (AppSettings.stripeStatus == 1) {
      Stripe.publishableKey = stripePublicKey;
      Stripe.merchantIdentifier = 'merchant.flutter.stripe.test';
      Stripe.urlScheme = 'flutterstripe';
      await Stripe.instance.applySettings();
    // }
  }

  static payWithPaymentSheet({
    required BuildContext context,
    String amount = "0",
    String currency = 'INR',
    String clientSecret = '',
    String paymentIntentId = '',
    String merchantDisplayName = "",
  }) async {  Stripe.publishableKey = stripePublicKey;
      Stripe.merchantIdentifier = 'merchant.flutter.stripe.test';
      Stripe.urlScheme = 'flutterstripe';
  //  await initStripe();
    try {
      // currContext = bcontext;
      //setting up Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
         
          // billingDetailsCollectionConfiguration:
          //     const BillingDetailsCollectionConfiguration(
          //         address: AddressCollectionMode.full,
          //         email: CollectionMode.always,
          //         name: CollectionMode.always,
          //         phone: CollectionMode.always),
          merchantDisplayName: merchantDisplayName,
        ),
      );

      //open payment sheet
      displayPaymentSheet(context);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  static void displayPaymentSheet(BuildContext context) async {
    try {
      await Stripe.instance.presentPaymentSheet();

      // InAppPurchaseRepository().walletUpdate(id: 0);

     Get.snackbar('title',
          "paymentSuccessfullyCompleted", colorText: Colors.white, backgroundColor: Colors.black87);
      Future.delayed(Duration.zero, () {
        // Navigator.pop(Constant.navigatorKey.currentContext!);
      });
    } on Exception catch (e) {
      if (e is StripeException) {
        Get.snackbar('title',
            'Error from Stripe: ${e.error.localizedMessage}', colorText: Colors.white, backgroundColor: Colors.black87);
      } else {
         Get.snackbar('title', 'Unforeseen error: ${e}', colorText: Colors.white, backgroundColor: Colors.black87);
      }
    }
  }

  static StripeTransactionResponse getPlatformExceptionErrorResult(err) {
    String message = "Something went wrong";
    if (err.code == 'cancelled') {
      message = "Transaction is cancelled";
    }
    return StripeTransactionResponse(
      message: message,
      success: false,
      status: 'cancelled',
    );
  }
}

class StripeTransactionResponse {
  final String? message, status;
  bool? success;

  StripeTransactionResponse({this.message, this.success, this.status});
}