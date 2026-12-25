// import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
// import 'package:fuodz/fundraising/controller/donation/donation_controller.dart';
// import 'package:fuodz/fundraising/controller/donation/donation_menual_controller.dart';
// import 'package:fuodz/fundraising/utils/size.dart';
// import 'package:fuodz/fundraising/widgets/adfund_wallet_widget/preview_charge_widget.dart';
// import 'package:fuodz/fundraising/widgets/buttons/primary_button_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fundraising/utils/custom_color.dart';
// import 'package:fuodz/fundraising/utils/dimensions.dart';
// import 'package:fuodz/fundraising/utils/strings.dart';
// import 'package:fuodz/fundraising/widgets/others/custom_appbar.dart';

// class DonatePreviewScreen extends StatelessWidget {
//   DonatePreviewScreen({super.key});
//   final controller = Get.put(DonationController());
//   final menualController = Get.put(DonationMenualController());
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: CustomColor.primaryBackgroundColor,
//       appBar: CustomAppBar(
//         centerTitle: true,
//         Strings.previewScreen,
//       ),
//       body: _bodyWidget(context),
//     );
//   }

//   _bodyWidget(BuildContext context) {
//     return SizedBox(
//       height: MediaQuery.of(context).size.height,
//       child: ListView(
//         physics: BouncingScrollPhysics(),
//         children: [
//           Container(
//             height: MediaQuery.of(context).size.height * 0.65,
//             margin: EdgeInsets.symmetric(
//               horizontal: Dimensions.marginSize * 0.5,
//               vertical: Dimensions.marginSize,
//             ),
//             padding: EdgeInsets.all(Dimensions.defaultPaddingSize * 0.3),
//             decoration: BoxDecoration(
//               border: Border.all(
//                 color: CustomColor.secondaryColor.withOpacity(
//                   0.50,
//                 ),
//               ),
//               borderRadius: BorderRadius.circular(
//                 Dimensions.inputTextBorderRadius,
//               ),
//             ),
//             child: ListView(
//               physics: const NeverScrollableScrollPhysics(),
//               children: [
//                 _customRowWidget(context),
//                 _dynamicWidget(context),
//                 _buttonWidget(
//                   context,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   _customRowWidget(BuildContext context) {
//     return Column(
//       children: [
//         PreviewChargeWidget(
//           title: Strings.enterAmount,
//           value: menualController.enterAmount.toString(),
//         ),
//         PreviewChargeWidget(
//           title: Strings.exchangeRate.tr,
//           value: menualController.exchangeRate.toString(),
//         ),
//         PreviewChargeWidget(
//           title: Strings.totalfee.tr,
//           value: menualController.totalFee.toString(),
//         ),
//         PreviewChargeWidget(
//           title: Strings.willGet.tr,
//           value: menualController.enterAmount.toString(),
//         ),
//         PreviewChargeWidget(
//           title: Strings.totalPayable.tr,
//           value: menualController.totalPayable.toString(),
//         ),
//       ],
//     );
//   }

//   _buttonWidget(BuildContext context) {
//     return menualController.isConfirmLoading
//         ? CustomLoadingAPI()
//         : Container(
//             margin: EdgeInsets.symmetric(vertical: Dimensions.marginSize),
//             child: PrimaryButtonWidget(
//               text: Strings.confirm,
//               onPressed: () {
//                 menualController.manualPaymentProcess();
//               },
//             ),
//           );
//   }

//   _dynamicWidget(BuildContext context) {
//     return Column(
//       crossAxisAlignment: crossStart,
//       children: [
//         ...menualController.inputFields.map((element) {
//           return element;
//         }).toList(),
//       ],
//     );
//   }
// }
