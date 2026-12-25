// import 'dart:ui';

// // import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:purchases_flutter/purchases_flutter.dart';

// import 'package:fuodz/streaming/common/common_fun.dart';
// import 'package:fuodz/streaming/common/custom_text_button.dart';
// // import 'package:fuodz/streaming/screen/membership_sheet/membership_sheet_controller.dart';
// import 'package:fuodz/streaming/screen/membership_sheet/widget/pro_card.dart';
// import 'package:fuodz/streaming/common/simple_gradient.dart';
// import 'package:fuodz/streaming/services/subscription_config.dart';
// import 'package:fuodz/streaming/utils/asset_res.dart';
// import 'package:fuodz/streaming/utils/color_res.dart';
// import 'package:fuodz/streaming/utils/const_res.dart';
// import 'package:fuodz/streaming/utils/font_res.dart';
// import 'package:fuodz/streaming/utils/theme.dart';

// class MembershipSheet extends StatelessWidget {
//   const MembershipSheet({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final controller = MembershipSheetController();
//     return BackdropFilter(
//       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//         decoration: BoxDecoration(
//             color: Theme.of(context).scaffoldBackgroundColor,
//             shape: const SmoothRectangleBorder(
//                 borderRadius: SmoothBorderRadius.vertical(
//                     top: SmoothRadius(cornerRadius: 30, cornerSmoothing: 1)))),
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               SizedBox(height: AppBar().preferredSize.height / 3),
//               Row(
//                 children: [
//                   Text(
//                     appName.toUpperCase(),
//                     style: Theme.of(context)
//                         .textTheme
//                         .titleLarge
//                         ?.copyWith(fontFamily: FontRes.extraBold, fontSize: 30),
//                   ),
//                   GradientText(
//                     ' ${S.of(context).pro} '.toUpperCase(),
//                     colors: const [ColorRes.bamboo, ColorRes.pastelOrange],
//                     style: const TextStyle(
//                       fontSize: 30.0,
//                       fontFamily: FontRes.extraBold,
//                     ),
//                     gradientDirection: GradientDirection.ltr,
//                   ),
//                   Image.asset(
//                     AssetRes.icGradientProCrown,
//                     height: 32,
//                     width: 32,
//                   )
//                 ],
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 S.of(context).upgradeToProAndGetUnlimitedAccessToAllPremium,
//                 style: const TextStyle(
//                     color: ColorRes.mountainMist,
//                     fontFamily: FontRes.medium,
//                     fontSize: 17,
//                     height: 1.5),
//               ),
//               const SizedBox(height: 30),
//               GetBuilder(
//                   id: controller.cardId,
//                   init: controller,
//                   builder: (controller) {
//                     return Column(
//                       children: List.generate(
//                         (controller.offering?.availablePackages.length ?? 0),
//                         (index) {
//                           Package? package =
//                               controller.offering?.availablePackages[index];
//                           return InkWell(
//                             onTap: () => controller.onProCardTap(index),
//                             child: ProCard(
//                               index: index,
//                               currentIndex: controller.cardIndex,
//                               package: package,
//                             ),
//                           );
//                         },
//                       ),
//                     );
//                   }),
//               const SizedBox(height: 30),
//               Text(
//                 S
//                     .of(context)
//                     .pleaseContactUsOnBelowAddressForAnyPaymentRelatedQueries,
//                 style: const TextStyle(
//                     color: ColorRes.mountainMist,
//                     fontFamily: FontRes.regular,
//                     fontSize: 14),
//                 textAlign: TextAlign.center,
//               ),
//               const Text(
//                 cSupportEmail,
//                 style: TextStyle(
//                     color: ColorRes.bamboo,
//                     fontFamily: FontRes.semiBold,
//                     fontSize: 14),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 30),
//               isPurchaseConfig
//                   ? CustomTextButton(
//                       title: S.of(context).subscribe,
//                       height: 58,
//                       radius: 15,
//                       onTap: controller.onSubscribeClick,
//                     )
//                   : RichText(
//                       textAlign: TextAlign.center,
//                       text: TextSpan(
//                         text:
//                             '${S.of(context).makeSureYouConfigurePurchasesBeforeTryingToGetThe}:\n',
//                         style: const TextStyle(
//                             color: ColorRes.mountainMist,
//                             fontFamily: FontRes.regular,
//                             fontSize: 14),
//                         children: [
//                           TextSpan(
//                             text: revenueCatErrorEmail,
//                             style: const TextStyle(
//                                 color: ColorRes.bamboo,
//                                 fontFamily: FontRes.semiBold,
//                                 fontSize: 12),
//                             recognizer: TapGestureRecognizer()
//                               ..onTap = () {
//                                 CommonFun.loadUrl(revenueCatErrorEmail);
//                               },
//                           ),
//                         ],
//                       ),
//                     ),
//               const SizedBox(height: 20),
//               InkWell(
//                 onTap: !isPurchaseConfig ? () {} : controller.restorePurchases,
//                 child: Text(
//                   !isPurchaseConfig ? '' : S.of(context).restorePurchase,
//                   style: const TextStyle(
//                       color: ColorRes.mountainMist,
//                       fontFamily: FontRes.regular,
//                       fontSize: 15),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Text(
//                 S
//                     .of(context)
//                     .theSubscriptionsRenewsAutomaticallyAsPerThePlanUnlessCancelled,
//                 style: TextStyle(
//                     color: isLightMode
//                         ? ColorRes.mountainMist
//                         : ColorRes.stormDust,
//                     fontFamily: FontRes.light,
//                     fontSize: 12),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 15),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
