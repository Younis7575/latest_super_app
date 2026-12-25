// import 'dart:developer';
// import 'dart:io';

// import 'package:flutter/services.dart';
// import 'package:purchases_flutter/purchases_flutter.dart';
// import 'package:fuodz/streaming/utils/const_res.dart';

// bool isSubscribe = false;
// bool isPurchaseConfig = false;

// class SubscriptionConfig {
//   Future<void> initPlatformState() async {
//     PurchasesConfiguration configuration;
//     if (Platform.isAndroid) {
//       if (ConstRes.androidKey.isNotEmpty) {
//         configuration = PurchasesConfiguration(ConstRes.androidKey);
//         Purchases.configure(configuration);
//       }
//     } else if (Platform.isIOS) {
//       if (ConstRes.appleKey.isNotEmpty) {
//         configuration = PurchasesConfiguration(ConstRes.appleKey);
//         // Purchases.setLogLevel(LogLevel.debug);
//         Purchases.configure(configuration);
//       }
//     }
//   }

//   Future<void> subscriptionListener() async {
//     try {
//       Purchases.addCustomerInfoUpdateListener((purchaserInfo) async {
//         if (purchaserInfo.latestExpirationDate == null ||
//             purchaserInfo.latestExpirationDate!.isEmpty) {
//           isSubscribe = false;
//           return;
//         }
//         DateTime dt1 =
//             DateTime.parse(purchaserInfo.latestExpirationDate ?? '').toLocal();
//         DateTime dt2 = DateTime.now();
//         log('DATE : {$dt1 == $dt2}');
//         if (dt1.compareTo(dt2) < 0) {
//           isSubscribe = false;
//         }
//         if (dt1.compareTo(dt2) > 0) {
//           isSubscribe = true;
//         }
//         log('✅ Subscription Status : ${isSubscribe ? 'Active' : 'InActive'}');
//       });
//     } on PlatformException catch (e) {
//       // Error fetching purchaser info
//       log('Hello : ${e.message.toString()}');
//     }
//   }

//   Future<void> checkIsConfigured() async {
//     isPurchaseConfig = await Purchases.isConfigured;
//   }

//   Future<LogInResult> login(String appUserID) async {
//     return await Purchases.logIn(appUserID);
//   }

//   Future<(CustomerInfo?, String?)> restorePurchase() async {
//     try {
//       CustomerInfo restoredInfo = await Purchases.restorePurchases();
//       return (restoredInfo, '');
//       // ... check restored customerInfo to see if entitlement is now active
//     } on PlatformException catch (e) {
//       return (null, e.message);
//       // Error restoring purchases
//     }
//   }

//   Future<(Offering?, String?)> fetchOfferings() async {
//     try {
//       Offerings offerings = await Purchases.getOfferings();
//       // Display current offering with offerings.current
//       return (offerings.current, '');
//     } on PlatformException catch (e) {
//       // Error restoring purchases
//       return (null, e.message);
//     }
//   }

//   Future<void> checkSubscriptionStatus() async {
//     try {
//       CustomerInfo customerInfo = await Purchases.getCustomerInfo();
//       if (customerInfo.entitlements.all[ConstRes.entitlementsID]?.isActive ==
//           true) {
//         // Grant user "pro" access
//         isSubscribe = true;
//       } else {
//         isSubscribe = false;
//       }
//     } on PlatformException catch (e) {
//       log(e.message.toString());
//       // Error fetching purchaser info
//     }
//   }

//   Future<(bool?, int?, String?)> makePurchase(
//       Offering? offering, int index) async {
//     try {
//       CustomerInfo customerInfo =
//           await Purchases.purchasePackage(offering!.availablePackages[index]);
//       bool isPro =
//           customerInfo.entitlements.all[ConstRes.entitlementsID]?.isActive ??
//               false;
//       return (isPro, 1, '');
//     } on PlatformException catch (e) {
//       return (false, 2, e.message);
//     }
//   }
// }
