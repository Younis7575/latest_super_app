
import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../model/couponmodel.dart';
import '../model/paymentoptionmodel.dart';
import '../model/paytmmodel.dart';
import '../model/successmodel.dart';
import '../utils/constant.dart';
import '../webservice/apiservices.dart';

class PaymentController extends GetxController {
  var paymentOptionModel = PaymentOptionModel().obs;
  var payTmModel = PayTmModel().obs;
  var successModel = SuccessModel().obs;
  var couponModel = CouponModel().obs;

  var loading = false.obs;
  var payLoading = false.obs;
  var couponLoading = false.obs;

  var currentPayment = ''.obs;
  var finalAmount = ''.obs;

  Future<void> getPaymentoption() async {
    loading.value = true;
    paymentOptionModel.value = await ApiService().getPaymentOption();

    debugPrint(
        "getPaymentOption status :==> ${paymentOptionModel.value.status}");
    debugPrint(
        "getPaymentOption message :==> ${paymentOptionModel.value.message}");

    loading.value = false;
  }

  Future<void> applyPackageCouponCode(
      String couponCode, String packageId) async {
    debugPrint("applyPackageCouponCode couponCode :==> $couponCode");
    debugPrint("applyPackageCouponCode packageId :==> $packageId");

    couponLoading.value = true;
    couponModel.value =
        await ApiService().applyPackageCoupon(couponCode, packageId);

    debugPrint(
        "applyPackageCouponCode status :==> ${couponModel.value.status}");
    debugPrint(
        "applyPackageCouponCode message :==> ${couponModel.value.message}");

    couponLoading.value = false;
  }

  Future<void> applyRentCouponCode(String couponCode, String videoId,
      String typeId, String videoType, String price) async {
    debugPrint("applyRentCouponCode couponCode :==> $couponCode");
    debugPrint("applyRentCouponCode videoId :==> $videoId");
    debugPrint("applyRentCouponCode typeId :==> $typeId");
    debugPrint("applyRentCouponCode videoType :==> $videoType");
    debugPrint("applyRentCouponCode price :==> $price");

    couponLoading.value = true;
    couponModel.value = await ApiService()
        .applyRentCoupon(couponCode, videoId, typeId, videoType, price);

    debugPrint("applyRentCouponCode status :==> ${couponModel.value.status}");
    debugPrint("applyRentCouponCode message :==> ${couponModel.value.message}");

    couponLoading.value = false;
  }

  void setFinalAmount(String? amount) {
    finalAmount.value = amount ?? '';
    debugPrint("setFinalAmount finalAmount :==> ${finalAmount.value}");
  }

  Future<void> getPaytmToken(
      String merchantID,
      String orderId,
      String customerID,
      String channelID,
      String txnAmount,
      String website,
      String callbackURL,
      String industryTypeID) async {
    debugPrint("getPaytmToken merchantID :=======> $merchantID");
    debugPrint("getPaytmToken orderId :==========> $orderId");
    debugPrint("getPaytmToken customerID :=======> $customerID");
    debugPrint("getPaytmToken channelID :========> $channelID");
    debugPrint("getPaytmToken txnAmount :========> $txnAmount");
    debugPrint("getPaytmToken website :==========> $merchantID");
    debugPrint("getPaytmToken callbackURL :======> $merchantID");
    debugPrint("getPaytmToken industryTypeID :===> $industryTypeID");

    loading.value = true;
    payTmModel.value = await ApiService().getPaytmToken(merchantID, orderId,
        customerID, channelID, txnAmount, website, callbackURL, industryTypeID);

    debugPrint("getPaytmToken status :===> ${payTmModel.value.status}");
    debugPrint("getPaytmToken message :==> ${payTmModel.value.message}");

    loading.value = false;
  }

  Future<void> addTransaction(
    String packageId,
    String description,
    String amount,
    String transactionId,
    String coin,
  ) async {
    debugPrint("addTransaction userID :==> ${Constant.userID}");
    debugPrint("addTransaction packageId :==> $packageId");

    payLoading.value = true;
    successModel.value = await ApiService().addTransaction(
      packageId,
      description,
      amount,
      transactionId,
      coin,
    );

    debugPrint("addTransaction status :==> ${successModel.value.status}");
    debugPrint("addTransaction message :==> ${successModel.value.message}");

    payLoading.value = false;
  }

  Future<void> addRentTransaction(String videoId, String amount, String typeId,
      String videoType, String couponCode) async {
    debugPrint("addRentTransaction userID :==> ${Constant.userID}");
    debugPrint("addRentTransaction videoId :==> $videoId");
    debugPrint("addRentTransaction couponCode :==> $couponCode");

    payLoading.value = true;
    successModel.value = await ApiService()
        .addRentTransaction(videoId, amount, typeId, videoType, couponCode);

    debugPrint("addRentTransaction status :==> ${successModel.value.status}");
    debugPrint("addRentTransaction message :==> ${successModel.value.message}");

    payLoading.value = false;
  }

  void setCurrentPayment(String? payment) {
    currentPayment.value = payment ?? '';
  }

  void clearController() {
    debugPrint("<================ clearController ================>");
    currentPayment.value = '';
    finalAmount.value = '';
    paymentOptionModel.value = PaymentOptionModel();
    successModel.value = SuccessModel();
  }
}
