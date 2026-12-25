import 'dart:convert';
import 'dart:io';
import 'package:fuodz/fitness/models/stripe_pay_model.dart';
import 'package:fuodz/fitness/network/network_utils.dart';
import 'package:http/http.dart' as http;
// import 'package:flutter_paystack/flutter_paystack.dart';
// import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
import 'package:fuodz/fitness/models/payment_list_model.dart';
import 'package:fuodz/fitness/network/rest_api.dart';
import 'package:fuodz/fitness/utils/app_config.dart';
import 'package:fuodz/fitness/utils/app_constants.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentController extends GetxController {
  // List of Payment Methods
  RxList<PaymentModel> paymentList = <PaymentModel>[].obs;

  // Selected Payment Keys and Configurations
  RxString selectedPaymentType = ''.obs;
  RxString stripPaymentKey = ''.obs;
  RxString stripPaymentPublishKey = ''.obs;
  RxString payStackPublicKey = ''.obs;
  RxString payPalTokenizationKey = ''.obs;
  RxString flutterWavePublicKey = ''.obs;
  RxString flutterWaveSecretKey = ''.obs;
  RxString flutterWaveEncryptionKey = ''.obs;
  RxString payTabsProfileId = ''.obs;
  RxString payTabsServerKey = ''.obs;
  RxString payTabsClientKey = ''.obs;
  RxString myFatoorahToken = ''.obs;
  RxString paytmMerchantId = ''.obs;
  RxString paytmMerchantKey = ''.obs;
  RxString razorKey = ''.obs;

  // Payment Method flags
  RxBool isPaytmTestType = true.obs;
  RxBool isFatrooahTestType = true.obs;
  RxBool loading = false.obs;
 
  // Razorpay plugin instance
  late Razorpay _razorpay;
  // final PaystackPlugin plugin = PaystackPlugin();
  // final CheckoutMethod method = CheckoutMethod.card;vjqk  

  @override
  void onInit() {
    super.onInit();
    initPaymentGateways();
  }

  Future<void> initPaymentGateways() async {
    // Fetch the payment methods from API
    // await paymentListApiCall();

    // if (paymentList.any((element) => element.type == PAYMENT_TYPE_STRIPE)) {
    //   Stripe.publishableKey = stripPaymentPublishKey.value;
    //   Stripe.merchantIdentifier = mStripeIdentifier;
    //   await Stripe.instance.applySettings().catchError((e) {
    //     print(e.toString());
    //   });
    // }

    // if (paymentList.any((element) => element.type == PAYMENT_TYPE_PAYSTACK)) {
    //   j.initialize(publicKey: payStackPublicKey.value);
    // }

    // if (paymentList.any((element) => element.type == PAYMENT_TYPE_RAZORPAY)) {
    //   _razorpay = Razorpay();
    //   _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    //   _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    //   _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    // }
  }

  Future<void> paymentListApiCall() async {
    loading.value = true;
    try {
      var response = await getPaymentApi(); // Assume this is your API call
      paymentList.addAll(response.data!);
      processPaymentGateways();
    } catch (error) {
      print(error.toString());
    } finally {
      loading.value = false;
    }
  }

  void processPaymentGateways() {
    for (var element in paymentList) {
      if (element.type == PAYMENT_TYPE_STRIPE) {
        stripPaymentKey.value = (element.isTest == 1
            ? element.testValue!.secretKey
            : element.liveValue!.secretKey)!;
        stripPaymentPublishKey.value = (element.isTest == 1
            ? element.testValue!.publishableKey
            : element.liveValue!.publishableKey)!;
      } else if (element.type == PAYMENT_TYPE_PAYSTACK) {
        payStackPublicKey.value = (element.isTest == 1
            ? element.testValue!.publicKey
            : element.liveValue!.publicKey)!;
      } else if (element.type == PAYMENT_TYPE_RAZORPAY) {
        razorKey.value = element.isTest == 1
            ? element.testValue!.keyId.validate()
            : element.liveValue!.keyId.validate();
      }
      // Add the remaining payment types similarly
    }
  }

  // Stripe Payment Handler
  Future<void> stripePay(double amount) async {
    try {
      Map<String, String> headers = {
        HttpHeaders.authorizationHeader: 'Bearer ${stripPaymentKey.value}',
        HttpHeaders.contentTypeHeader: 'application/x-www-form-urlencoded',
      };

      var request = http.Request('POST', Uri.parse(stripeURL));
      request.bodyFields = {
        'amount':
            '${(amount * 100).toInt()}', // Convert amount to cents for Stripe
        'currency': 'usd',
      };
      request.headers.addAll(headers);

      // Send the request and wait for a response
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(
          streamedResponse); // Convert StreamedResponse to Response

      if (response.statusCode == 200) {
        var stripePayModel =
            StripePayModel.fromJson(json.decode(response.body));

        // Present the payment sheet
        // await Stripe.instance.presentPaymentSheet(
        //   // params: PaymentSheetParameters(
        //   //   paymentIntentClientSecret: stripePayModel.clientSecret!,
        //   //   merchantDisplayName: 'Your App Name',
        //   // ),
        // );
      } else {
        print('Failed to get payment intent: ${response.statusCode}');
      }
    } catch (e) {
      print('Stripe payment failed: $e');
    }
  }

  // Razorpay Handlers
  void razorPayPayment(double amount) {
    var options = {
      'key': razorKey.value,
      'amount': (amount * 100).toInt(),
      'name': 'Your App',
      'description': 'Payment',
      'prefill': {
        'contact': '1234567890', // Example Contact
        'email': 'email@example.com'
      },
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      print('Error: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    print('Payment Successful: ${response.paymentId}');
    paymentConfirm();
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print('Payment Error: ${response.code} - ${response.message}');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print('External Wallet: ${response.walletName}');
  }

  // Confirm the payment
  Future<void> paymentConfirm() async {
    print('Payment confirmed');
    // Your logic for payment confirmation
  }

// Add more functions for other payment gateways similarly...
}
