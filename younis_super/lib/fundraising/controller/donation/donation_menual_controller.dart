// import 'package:flutter/cupertino.dart';
// import 'package:get/get.dart';
// import '../../backend/model/common/common_success_model.dart';
// import '../../backend/services/api_services.dart';
// import '../../routes/routes.dart';
// import '../../utils/dimensions.dart';
// import '../../backend/model/donation/menual_donation_model.dart';
// import '../../widgets/inputs/input_field_widget.dart';
// import '../../widgets/others/donation_manual_image.dart';

// class DonationMenualController extends GetxController {
//   List<TextEditingController> inputFieldControllers = [];
//   final trackController = TextEditingController();
//   RxList inputFields = [].obs;
//   List<String> listImagePath = [];
//   List<String> listFieldName = [];
//   RxBool hasFile = false.obs;
//   //!
//   RxString enterAmount = "".obs;
//   RxString exchangeRate = "".obs;
//   RxString totalFee = "".obs;
//   RxString totalPayable = "".obs;

//   RxString trx = ''.obs;
//   RxString selectedCurrencyAlias = "".obs;

//   @override
//   void onInit() {
//     super.onInit();
//   }

//   final _isLoading = false.obs;

//   bool get isLoading => _isLoading.value;

//   late ManualDonationGatewayModel _manualDonationGatewayModel;

//   ManualDonationGatewayModel get manualDonationGatewayModel =>
//       _manualDonationGatewayModel;

// //   // --------------------------- Api function ----------------------------------
// //   // Manual Payment Get Gateway process function
// //   Future<ManualDonationGatewayModel> manualDonationGatewayProcess(
// //       inputBody) async {
// //     _isLoading.value = true;
// //     inputFields.clear();
// //     listImagePath.clear();
// //     listFieldName.clear();
// //     inputFieldControllers.clear();
// //     update();

// //     await ApiServices.menualDonationAPi(body: inputBody).then((value) {
// //       _manualDonationGatewayModel = value!;
// //       //-------------------------- Process inputs start ------------------------
// //       final data = _manualDonationGatewayModel.data.inputFields;

// //       for (int item = 0; item < data.length; item++) {
// //         // make the dynamic controller
// //         var textEditingController = TextEditingController();
// //         inputFieldControllers.add(textEditingController);

// //         // make dynamic input widget
// //         if (data[item].type.contains('file')) {
// //           hasFile.value = true;
// //           inputFields.add(
// //             Container(
// //               child: Padding(
// //                 padding: const EdgeInsets.only(bottom: 8.0),
// //                 child: DonationManualImageWidget(
// //                   labelName: data[item].label,
// //                   fieldName: data[item].name,
// //                 ),
// //               ),
// //             ),
// //           );
// //         } else if (data[item].type.contains('text') ||
// //             data[item].type.contains('textarea')) {
// //           inputFields.add(
// //             Column(
// //               children: [
// //                 InputFieldWidget(
// //                   paddings: EdgeInsets.only(
// //                       left: Dimensions.widthSize,
// //                       right: Dimensions.widthSize,
// //                       top: Dimensions.heightSize * 0.5),
// //                   controller: inputFieldControllers[item],
// //                   hint: data[item].label,
// //                   isValidator: data[item].required,
// //                   //label: data[item].label,

// //                   // inputFormatters: [
// //                   //   LengthLimitingTextInputFormatter(
// //                   //     int.parse(
// //                   //       data[item].validation.max.toString(),
// //                   //     ),
// //                   //   ),
// //                   // ],
// //                 ),
// //               ],
// //             ),
// //           );
// //         }
// //       }

// //       trx.value = _manualDonationGatewayModel.data.paymentInformations.trx;

// //       enterAmount.value =
// //           _manualDonationGatewayModel.data.paymentInformations.requestAmount;
// //       exchangeRate.value =
// //           _manualDonationGatewayModel.data.paymentInformations.exchangeRate;
// //       totalFee.value =
// //           _manualDonationGatewayModel.data.paymentInformations.totalCharge;
// //       totalPayable.value =
// //           _manualDonationGatewayModel.data.paymentInformations.payableAmount;

// //       _isLoading.value = false;
// //       Get.toNamed(Routes.donatePreviewScreen);
// //       update();
// //     }).catchError((onError) {
// //       _isLoading.value = false;
// //       print(onError);
// //     });

// //     update();
// //     return _manualDonationGatewayModel;
// //   }

// // //confirm
//   // final _isConfirmLoading = false.obs;

//   // bool get isConfirmLoading => _isConfirmLoading.value;

//   // late CommonSuccessModel _manualDonationConfirmModel;

//   // CommonSuccessModel get manualDonationConfirmModel =>
//   //     _manualDonationConfirmModel;

//   // Future<CommonSuccessModel> manualPaymentProcess() async {
//   //   _isConfirmLoading.value = true;
//   //   Map<String, String> inputBody = {
//   //     'track': trx.value,
//   //   };
//   //   final data = _manualDonationGatewayModel.data.inputFields;

//   //   for (int i = 0; i < data.length; i += 1) {
//   //     if (data[i].type != 'file') {
//   //       inputBody[data[i].name] = inputFieldControllers[i].text;
//   //     }
//   //   }

//   //   await ApiServices.donationMultipartMenualAPi(
//   //           body: inputBody, fieldList: listFieldName, pathList: listImagePath)
//   //       .then((value) {
//   //     _manualDonationConfirmModel = value!;
//   //     _isConfirmLoading.value = false;
//   //     update();

//   //     _goToSuccessScreen();
//   //   }).catchError((onError) {
//   //     print(onError);
//   //     _isConfirmLoading.value = false;
//   //   });
//   //   _isConfirmLoading.value = false;
//   //   update();
//   //   return _manualDonationConfirmModel;
//   // }

//   void _goToSuccessScreen() {
//     // Get.offAllNamed(
//     //   Routes.congratulations,
//     //   arguments: [
//     //     Assets.confirmation,
//     //     Strings.congratulations,
//     //     Strings.donationSuccessfully,
//     //     Routes.dashBoardScreen,
//     //   ],
//     // );
//   }
// }
