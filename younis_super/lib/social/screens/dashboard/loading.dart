// import 'package:flutter/services.dart';
// import 'package:fuodz/social/helper/imports/common_import.dart';

// // import 'package:local_auth/error_codes.dart' as auth_error;
// // import 'package:local_auth/local_auth.dart';

// import '../../controllers/misc/subscription_packages_controller.dart';
// import '../../manager/socket_manager.dart';
// import '../../util/shared_prefs.dart';
// import '../login_sign_up/set_user_name.dart';
// import '../login_sign_up/tutorial_screen.dart';
// import 'dashboard_screen.dart';

// class LoadingScreen extends StatefulWidget {
//   const LoadingScreen({Key? key}) : super(key: key);

//   @override
//   State<LoadingScreen> createState() => _LoadingScreenState();
// }

// class _LoadingScreenState extends State<LoadingScreen> {
//   

//   late bool haveBiometricLogin = false;
//   RxInt bioMetricType = 0.obs;

//   @override
//   void initState() {
//     super.initState();
//   }

//   openNextScreen() {
//     if (_userProfileManager.isLogin == true) {
//       packageController.initiate();
//       if (AuthServices.currentUser!.name.isNotEmpty) {
//         Get.offAll(() => const DashboardScreen());

//         getIt<SocketManager>().connect();
//       } else {
//         Get.offAll(() => const Setname());
//       }
//     } else {
//       Get.offAll(() => const TutorialScreen());
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         backgroundColor: AppColorConstants.backgroundColor,
//         body: FutureBuilder<void>(
//             future: checkBiometric(),
//             // a previously-obtained Future<String> or null
//             builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
//               return bioMetricType.value == 0
//                   ? Container()
//                   : Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Image.asset(
//                             bioMetricType.value == 1
//                                 ? 'assets/face-id.png'
//                                 : 'assets/fingerprint.png',
//                             height: 80,
//                             width: 80,
//                             color: AppColorConstants.themeColor,
//                           ),
//                           const SizedBox(
//                             height: 50,
//                           ),
//                           Heading4Text(appLockedString.tr,
//                               weight: TextWeight.medium),
//                           const SizedBox(
//                             height: 10,
//                           ),
//                           Heading4Text(
//                             bioMetricType.value == 1
//                                 ? unlockAppWithFaceIdString.tr
//                                 : unlockAppWithTouchIdString.tr,
//                           ),
//                           const SizedBox(
//                             height: 50,
//                           ),
//                           Heading3Text(
//                             bioMetricType.value == 1
//                                 ? useFaceIdString.tr
//                                 : useTouchIdString.tr,
//                             color: AppColorConstants.themeColor,
//                           ).ripple(() {
//                             biometricLogin();
//                           }),
//                         ],
//                       ),
//                     );
//             }));
//   }
// }
