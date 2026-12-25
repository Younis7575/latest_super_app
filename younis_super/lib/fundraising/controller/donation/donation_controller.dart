
import 'package:fuodz/client/models/wallet.dart';
import 'package:fuodz/client/requests/wallet.request.dart';
import 'package:fuodz/fundraising/controller/dashboard/dashbaord_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:fuodz/services/auth.service.dart';
import '../../backend/model/donation/donation_balance_model.dart';
import '../../backend/services/api_services.dart';

class DonationController extends GetxController {
  RxInt selectAmount = 0.obs;
  RxInt selectGateway = 1.obs;
  RxBool monthlyDonate = false.obs;
  RxBool isEnterAmount = false.obs;

  final idController = Get.put(FundraisingDashboardController());

  final enterAmountController = TextEditingController();
  final amountTextController = TextEditingController();
  final depositMethod = TextEditingController();

  final cardNumberController = TextEditingController();
  final cardExpiryController = TextEditingController();
  final cardCVCController = TextEditingController();

  final cardHolderNameController = TextEditingController();
  final cardExpiryDateController = TextEditingController();
  final cardCvvController = TextEditingController();

  // late Datum selectedGateway;

  RxString selectedCurrencyAlias = "".obs;
  RxString selectedCurrencyName = "Select Method".obs;
  RxString selectedCurrencyType = "".obs;
  RxString selectedAmount = "".obs;
  RxString selectedGatewaySlug = "".obs;
  RxString currencyCode = "".obs;
  RxString gatewayTrx = "".obs;
  RxInt selectedCurrencyId = 0.obs;
  RxInt fee = 0.obs;
  RxInt limitMin = 0.obs;
  RxInt limitMax = 0.obs;

  RxDouble rate = 0.0.obs;
  List<int> indexList = [];
  // List<Datum> gatewayList = [];

  // final manualPaymentController = Get.put(DonationMenualController());

  @override
  void onInit() {
    // donationInfoAPi();
    super.onInit();
  }

  // late DonationInfoModel _donationInfoModel;
  // DonationInfoModel get donationInfoModel => _donationInfoModel;

  final _isLoading = false.obs;
  bool get isLoading => _isLoading.value;
  final _isFormLoading = false.obs;
  bool get isFormLoading => _isFormLoading.value;
  final _isStripeLoading = false.obs;
  bool get isStripeLoading => _isStripeLoading.value;

  // Future<DonationInfoModel> donationInfoAPi() async {
  //   _isLoading.value = true;
  //   update();

  //   await ApiServices.donationInfoApi().then((value) {
  //     _donationInfoModel = value!;
  //     _donationInfoModel.data.forEach((gateway) {
  //       gatewayList.add(
  //         Datum(
  //           alias: gateway.alias,
  //           name: gateway.name,
  //           amount: gateway.amount,
  //           type: gateway.type,
  //         ),
  //       );
  //     });

  //     update();
  //   }).catchError((onError) {
  //     print(onError);
  //     _isLoading.value = false;
  //     update();
  //   });

  //   _isLoading.value = false;
  //   update();
  //   return _donationInfoModel;
  // }

//

  // Future<AutomaticDonationPaypalGatewayModel>
  //     automaticDonationPaypalGatewaysProcess(inputBody) async {
  //   _isPaypalLoading.value = true;
  //   update();
  //   await ApiServices.automaticDonationPaypalGatewayModel(body: inputBody)
  //       .then((value) {
  //     _automaticDonationPaypalGatewayModel = value!;
  //     _isPaypalLoading.value = false;
  //     update();
  //     Get.toNamed(Routes.webDonationScreen);
  //   }).catchError((onError) {
  //     print(onError);
  //     _isPaypalLoading.value = false;
  //   });

  //   _isPaypalLoading.value = false;

  //   update();
  //   return _automaticDonationPaypalGatewayModel;
  // }

  // Automatic Payment Stripe Gateway Model

  // late AutomaticModelStripeGatewayModel _automaticModelStripeGatewayModel;

  // AutomaticModelStripeGatewayModel get automaticModelStripeGatewayModel =>
  //     _automaticModelStripeGatewayModel;

  // Future<AutomaticModelStripeGatewayModel>
  //     automaticDonationStripeGatewaysProcess(inputBody) async {
  //   _isStripeLoading.value = true;
  //   update();

  //   await ApiServices.automaticModelStripeGatewayModel(body: inputBody)
  //       .then((value) {
  //     _automaticModelStripeGatewayModel = value!;
  //     gatewayTrx.value =
  //         _automaticModelStripeGatewayModel.data.paymentInformations.trx;
  //     update();

  //     Get.toNamed(Routes.stripeScreen);
  //   }).catchError((onError) {
  //     print(onError);
  //     _isStripeLoading.value = false;
  //   });

  //   _isStripeLoading.value = false;

  //   update();
  //   return _automaticModelStripeGatewayModel;
  // }

//stripe confirm

  // late CommonSuccessModel _stripeDonationPaypalGatewayModel;

  // CommonSuccessModel get stripeDonationPaypalGatewayModel =>
  //     _stripeDonationPaypalGatewayModel;
  // // Stripe Payment Gateway process function
  // Future<CommonSuccessModel> stripeDonationConfirmProcess(context) async {
  //   _isLoading.value = true;
  //   update();
  //   Map<String, dynamic> inputBody = {
  //     'track': gatewayTrx.value,
  //     'name': cardHolderNameController.text,
  //     'cardNumber': cardNumberController.text.removeAllWhitespace,
  //     'cardExpiry':
  //         "${cardExpiryDateController.text.split('/')[0]}/${cardExpiryDateController.text.split('/')[1]}",
  //     'cardCVC': cardCvvController.text,
  //     'payment_type': "DONATION",
  //   };

  //   await ApiServices.stripeDonationConfirmApi(body: inputBody).then((value) {
  //     _stripeDonationPaypalGatewayModel = value!;
  //     _goToSuccessScreen(context);
  //     update();
  //   }).catchError((onError) {
  //     print(onError);
  //     _isLoading.value = false;
  //   });

  //   _isLoading.value = false;

  //   update();
  //   return _stripeDonationPaypalGatewayModel;
  // }

  // void _goToSuccessScreen(context) {
  // Get.offAllNamed(
  //   Routes.congratulations,
  //   arguments: [
  //     Assets.confirmation,
  //     Strings.congratulations,
  //     Strings.donationSuccessfully,
  //     Routes.dashBoardScreen,
  //   ],
  // );
  // }
  ////! blance donation

  late DonationBalanceModel _balanceDonationGateway;

  DonationBalanceModel get balanceDonationGateway => _balanceDonationGateway;
  // // Stripe Payment Gateway process function
  Future<DonationBalanceModel> balanceDonationProcess(context) async {
    _isFormLoading.value = true;
    update();
    Wallet wallet = await WalletRequest().walletBalance();
    if (wallet.balance! >= double.parse(enterAmountController.text)) {
      var user = await AuthServices.getCurrentUser();

      ApiServices.donationBalacnceApi(body: {
        "campaign_id": idController.id.value,
        "user_id": user.id,
        'amount': double.parse(enterAmountController.text),
        'currency': '',
        'payment_method': "wallet",
      }).then((value) {
        // log(value.toString());
        // _balanceDonationGateway = value!;
        // _goSuccessScreen(context);
        if (value == null) {
          // The server refused; ApiMethod has already shown the reason.
          _isFormLoading.value = false;
          update();
          return;
        }
        Get.back();
        Get.snackbar('Success', 'Thanks for paying the donation', colorText: Colors.white, backgroundColor: Colors.black87);
        update();
      }).catchError((onError) {
        print(onError);
        _isFormLoading.value = false;
      });

      _isFormLoading.value = false;

      update();
      return _balanceDonationGateway;
    } else {
      _isFormLoading.value = false;
      update();
      Get.snackbar('Error', 'Wallet amount is ${wallet.balance}', colorText: Colors.white, backgroundColor: Colors.black87);
      return _balanceDonationGateway;
    }
  }

  void _goSuccessScreen(context) {
    // Get.offAllNamed(
    //   Routes.congratulations,
    //   arguments: [
    //     Assets.confirmation,
    //     Strings.congratulations,
    //     Strings.donationSuccessfully,
    //     Routes.dashBoardScreen,
    //   ],
    // );
  }

  donationProceed() async {
    Map<String, dynamic> inputBody = {
      "campaign_id": idController.id.value,
      'amount': double.parse(enterAmountController.text),
      'currency': selectedCurrencyAlias.value,
      'payment_type': "DONATION",
    };

    balanceDonationProcess(inputBody);
  }
}
