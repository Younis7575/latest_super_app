// import 'package:flutter/material.dart';
// import 'package:flutter_inappwebview/flutter_inappwebview.dart';
// import 'package:get/get.dart';

// import 'package:fuodz/fundraising/backend/utils/custom_loading_api.dart';
// import 'package:fuodz/fundraising/routes/routes.dart';
// import 'package:fuodz/fundraising/utils/custom_color.dart';
// import 'package:fuodz/fundraising/utils/strings.dart';
// import 'package:fuodz/fundraising/widgets/others/appbar_widget.dart';
// import '../../../controller/donation/donation_controller.dart';

// class WebDonationScreen extends StatelessWidget {
//   WebDonationScreen({super.key});

//   final controller = Get.put(DonationController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBarWidget(
//         text: Strings.paypalPayment.tr,
//         onTap: () {
//           Get.offAllNamed(Routes.dashBoardScreen);
//         },
//         actions: [
//           IconButton(
//               onPressed: () {
//                 Get.offAllNamed(Routes.dashBoardScreen);
//               },
//               icon: Icon(
//                 Icons.home,
//                 color: Get.isDarkMode
//                     ? CustomColor.whiteColor
//                     : CustomColor.blackColor,
//               ))
//         ],
//       ),
//       body: Obx(
//         () => controller.isLoading
//             ? CustomLoadingAPI(
//                 color: CustomColor.primaryColor,
//               )
//             : _bodyWidget(context),
//       ),
//     );
//   }

//   _bodyWidget(BuildContext context) {
//     var paymentUrl = '';
//     final data = controller.automaticDonationPaypalGatewayModel.data.url;
//     for (int i = 0; i < data.length; i++) {
//       if (data[i].rel.contains('approve')) {
//         paymentUrl = data[i].href;
//       }
//     }
//     return InAppWebView(
//       initialUrlRequest: URLRequest(url: Uri.parse(paymentUrl)),
//       onWebViewCreated: (InAppWebViewController controller) {},
//       onProgressChanged: (InAppWebViewController controller, int progress) {},
//     );
//   }
// }
