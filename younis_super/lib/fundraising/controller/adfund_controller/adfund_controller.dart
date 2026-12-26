// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../utils/custom_color.dart';
// import '../../utils/dimensions.dart';
// import '../../backend/model/add_money_model/add_money_info_model.dart';
// import '../../backend/model/add_money_model/paypal_confirm_model.dart';
// import '../../backend/model/add_money_model/stripe_gateway_model.dart';
// import '../../backend/model/common/common_success_model.dart';
// import '../../backend/services/api_services.dart';
// import '../../routes/routes.dart';
// import '../../utils/assets.dart';
// import '../../utils/strings.dart';
// import 'menual_controller.dart';

// class AddFundController extends GetxController {
//   final amountTextController = TextEditingController();
//   final depositMethod = TextEditingController();

//   final cardNumberController = TextEditingController();
//   final cardExpiryController = TextEditingController();
//   final cardCVCController = TextEditingController();

//   final cardHolderNameController = TextEditingController();
//   final cardExpiryDateController = TextEditingController();
//   final cardCvvController = TextEditingController();

//   RxString baseCurrency = "".obs;
//   RxString selectedCurrencyAlias = "".obs;
//   RxString selectedCurrencyName = "Select Method".obs;
//   RxString selectedCurrencyType = "".obs;
//   RxString selectedGatewaySlug = "".obs;
//   RxString currencyCode = "".obs;
//   RxString gatewayTrx = "".obs;
//   RxInt selectedCurrencyId = 0.obs;
//   RxInt fee = 0.obs;
//   RxInt limitMin = 0.obs;
//   RxInt limitMax = 0.obs;
//   RxInt percentCharge = 0.obs;
//   RxDouble rate = 0.0.obs;
//   List<int> indexList = [];
//   List<Currency> currencyList = [];

//   final manualPaymentController = Get.put(ManualPaymentController());

//   @override
//   void onInit() {
//     getAddMoneyInfo();
//     super.onInit();
//   }

//   late AddMoneyInfoModel _addMoneyInfoModel;
//   AddMoneyInfoModel get addMoneyInfoModel => _addMoneyInfoModel;

//   final _isLoading = false.obs;
//   bool get isLoading => _isLoading.value;
//   final _isPaypalLoading = false.obs;
//   bool get isPaypalLoading => _isPaypalLoading.value;
//   final _isStripeLoading = false.obs;
//   bool get isStripeLoading => _isStripeLoading.value;

//   Future<AddMoneyInfoModel> getAddMoneyInfo() async {
//     _isLoading.value = true;
//     update();

//     await ApiServices.addMoneyGetApi().then((value) {
//       _addMoneyInfoModel = value!;

//       _addMoneyInfoModel.data.gateways.forEach((gateways) {
//         gateways.currencies.forEach((currency) {
//           currencyList.add(
//             Currency(
//               id: currency.id,
//               paymentGatewayId: currency.paymentGatewayId,
//               name: currency.name,
//               alias: currency.alias,
//               currencyCode: currency.currencyCode,
//               currencySymbol: currency.currencySymbol,
//               minLimit: currency.minLimit,
//               maxLimit: currency.maxLimit,
//               percentCharge: currency.percentCharge,
//               fixedCharge: currency.fixedCharge,
//               rate: currency.rate,
//               createdAt: currency.createdAt,
//               updatedAt: currency.updatedAt,
//               image: currency.image,
//               type: currency.type,
//             ),
//           );
//         });
//       });
//       Currency currency =
//           _addMoneyInfoModel.data.gateways.first.currencies.first;
//       Gateway gateway = _addMoneyInfoModel.data.gateways.first;

//       selectedCurrencyAlias.value = currency.alias;
//       selectedCurrencyType.value = currency.type;
//       selectedGatewaySlug.value = gateway.slug;
//       selectedCurrencyId.value = currency.id;
//       selectedCurrencyName.value = currency.name;

//       fee.value = currency.fixedCharge;
//       limitMin.value = currency.minLimit;
//       limitMax.value = currency.maxLimit;
//       percentCharge.value = currency.fixedCharge;
//       rate.value = currency.rate;

//       //Base Currency
//       baseCurrency.value = _addMoneyInfoModel.data.baseCurr;

//       update();
//     }).catchError((onError) {
//       print(onError);
//       _isLoading.value = false;
//       update();
//     });

//     _isLoading.value = false;
//     update();
//     return _addMoneyInfoModel;
//   }

//   late AutomaticPaymentPaypalGatewayModel _automaticPaymentPaypalGatewayModel;

//   AutomaticPaymentPaypalGatewayModel get automaticPaymentPaypalGatewayModel =>
//       _automaticPaymentPaypalGatewayModel;

//   Future<AutomaticPaymentPaypalGatewayModel>
//       automaticPaymentPaypalGatewaysProcess(inputBody) async {
//     _isPaypalLoading.value = true;
//     update();
//     await ApiServices.automaticPaymentPaypalGatewayApi(body: inputBody)
//         .then((value) {
//       _automaticPaymentPaypalGatewayModel = value!;
//       update();
//       Get.toNamed(Routes.webPaymentScreen);
//     }).catchError((onError) {
//       print(onError);
//       _isPaypalLoading.value = false;
//     });

//     _isPaypalLoading.value = false;

//     update();
//     return _automaticPaymentPaypalGatewayModel;
//   }

//   // Automatic Payment Stripe Gateway Model
//   late AutomaticPaymentStripeGatewayModel _automaticPaymentStripeGatewayModel;

//   AutomaticPaymentStripeGatewayModel get automaticPaymentStripeGatewayModel =>
//       _automaticPaymentStripeGatewayModel;

//   Future<AutomaticPaymentStripeGatewayModel>
//       automaticPaymentStripeGatewaysProcess(inputBody) async {
//     _isStripeLoading.value = true;
//     update();

//     await ApiServices.automaticPaymentStripeGatewayApi(body: inputBody)
//         .then((value) {
//       _automaticPaymentStripeGatewayModel = value!;
//       gatewayTrx.value =
//           _automaticPaymentStripeGatewayModel.data.paymentInformations.trx;
//       update();

//       Get.toNamed(Routes.stripeAnimatedScreen);
//     }).catchError((onError) {
//       print(onError);
//       _isStripeLoading.value = false;
//     });

//     _isStripeLoading.value = false;

//     update();
//     return _automaticPaymentStripeGatewayModel;
//   }

// //stripe confirm

//   late CommonSuccessModel _stripePaymentPaypalGatewayModel;

//   CommonSuccessModel get stripePaymentPaypalGatewayModel =>
//       _stripePaymentPaypalGatewayModel;
//   // Stripe Payment Gateway process function
//   Future<CommonSuccessModel> stripePaymentGatewaysProcess(context) async {
//     _isLoading.value = true;
//     update();
//     Map<String, dynamic> inputBody = {
//       'track': gatewayTrx.value,
//       'name': cardHolderNameController.text,
//       'cardNumber': cardNumberController.text.removeAllWhitespace,
//       'cardExpiry':
//           "${cardExpiryDateController.text.split('/')[0]}/${cardExpiryDateController.text.split('/')[1]}",
//       'cardCVC': cardCvvController.text,
//       'payment_type': "ADD-MONEY",
//     };

//     await ApiServices.stripeConfirmApi(body: inputBody).then((value) {
//       _stripePaymentPaypalGatewayModel = value!;
//       _goToSuccessScreen(context);
//       update();
//     }).catchError((onError) {
//       print(onError);
//       _isLoading.value = false;
//     });

//     _isLoading.value = false;

//     update();
//     return _stripePaymentPaypalGatewayModel;
//   }

//   void _goToSuccessScreen(context) {
//     // Get.offAllNamed(
//     //   Routes.congratulations,
//     //   arguments: [
//     //     Assets.confirmation,
//     //     Strings.congratulations,
//     //     Strings.yourMoneyHasBeenSuccessfully,
//     //     Routes.dashBoardScreen,
//     //   ],
//     // );
//   }

//   paymentProceed() {
//     Map<String, dynamic> inputBody = {
//       'amount': int.parse(amountTextController.text),
//       'currency': selectedCurrencyAlias.value,
//       'payment_type': "ADD-MONEY",
//     };

//     switch (selectedCurrencyType.value) {
//       case "AUTOMATIC":
//         {
//           if (selectedCurrencyAlias.contains('stripe')) {
//             automaticPaymentStripeGatewaysProcess(inputBody);
//           } else {
//             automaticPaymentPaypalGatewaysProcess(inputBody);
//             print('paypal');
//           }
//         }
//         break;
//       case "MANUAL":
//         {
//           manualPaymentController.manualPaymentGatewaysProcess(inputBody);
//         }
//         break;
//     }
//   }

//   //!keyboard input

//   List<String> totalAmount = [];

//   RxString selectItem = ''.obs;
//   List<String> keyboardItemList = [
//     '1',
//     '2',
//     '3',
//     '4',
//     '5',
//     '6',
//     '7',
//     '8',
//     '9',
//     '.',
//     '0',
//     '<'
//   ];

//   inputItem(int index) {
//     return InkWell(
//       overlayColor: MaterialStateProperty.all(Colors.transparent),
//       onLongPress: () {
//         if (index == 11) {
//           if (totalAmount.isNotEmpty) {
//             totalAmount.clear();
//             amountTextController.text = totalAmount.join('');
//           } else {
//             return;
//           }
//         }
//       },
//       onTap: () {
//         if (index == 11) {
//           if (totalAmount.isNotEmpty) {
//             totalAmount.removeLast();
//             amountTextController.text = totalAmount.join('');
//           } else {
//             return;
//           }
//         } else {
//           if (totalAmount.contains('.') && index == 9) {
//             return;
//           } else {
//             totalAmount.add(keyboardItemList[index]);
//             amountTextController.text = totalAmount.join('');
//             debugPrint(totalAmount.join(''));
//           }
//         }
//       },
//       child: Center(
//         child: Text(keyboardItemList[index],
//             style: GoogleFonts.nunito(
//                 color: CustomColor.primaryColor,
//                 fontSize: Dimensions.smallTextSize * 2,
//                 fontWeight: FontWeight.w700)),
//       ),
//     );
//   }
// }
