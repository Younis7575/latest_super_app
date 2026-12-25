// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/streaming/controller/base_controller.dart';
// // import 'package:fuodz/streaming/services/subscription_config.dart';

// class MembershipSheetController extends BaseController {
//   String cardId = "card";

//   int cardIndex = 0;

//   // Offering? offering;
//   final SubscriptionConfig _subscriptionConfig = SubscriptionConfig();

//   void onProCardTap(int index) {
//     cardIndex = index;
//     update([cardId]);
//   }

//   @override
//   void onReady() {
//     fetchOffering();
//     super.onReady();
//   }

//   void fetchOffering() async {
//     startLoading();
//     _subscriptionConfig.fetchOfferings().then((value) {
//       stopLoading();
//       if (value.$1 != null) {
//         offering = value.$1;
//         update([cardId]);
//       }
//     });
//   }

//   void onSubscribeClick() async {
//     if (offering?.availablePackages == null) {
//       return;
//     }
//     HapticFeedback.mediumImpact();
//     startLoading();
//     _subscriptionConfig.makePurchase(offering, cardIndex).then((value) {
//       stopLoading();
//       if (value.$2 == 1) {
//         if (value.$1 == true) {
//           isSubscribe = true;
//           Get.back();
//           showSnackBar(S.current.congratulationsYouGetAProSubscription);
//         } else {
//           isSubscribe = false;
//           showSnackBar(S.current.failedSubscription);
//         }
//         update();
//       } else {
//         showSnackBar(value.$3);
//       }
//     });
//   }

//   void restorePurchases() async {
//     startLoading();
//     _subscriptionConfig.restorePurchase().then((value) {
//       stopLoading();

//       if (value.$1 == null) {
//         showSnackBar(value.$2);
//       } else {
//         DateTime dt1 =
//             DateTime.parse(value.$1?.latestExpirationDate ?? '').toLocal();
//         DateTime dt2 = DateTime.now();
//         if (dt1.compareTo(dt2) < 0) {
//           isSubscribe = false;

//           showSnackBar(S.current.failedToPurchase);
//         }
//         if (dt1.compareTo(dt2) > 0) {
//           isSubscribe = true;
//           Get.back();
//           showSnackBar(S.current.purchaseSuccessfully);

//           Get.back();
//         }
//         update();
//       }
//     });
//   }
// }
