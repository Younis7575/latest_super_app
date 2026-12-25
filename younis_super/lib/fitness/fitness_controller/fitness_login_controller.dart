// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:fuodz/client/models/vendor_type.dart';
// import 'package:fuodz/fitness/extensions/common.dart';
// import 'package:fuodz/fitness/utils/app_constants.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fitness/screens/dashboard_screen.dart'; 
// import 'package:fuodz/fitness/utils/app_common.dart';
// import 'package:fuodz/fitness/service/auth_service.dart'; 
// import 'package:fuodz/fitness/network/rest_api.dart';
// import 'package:nb_utils/nb_utils.dart';

// class FitnessSignInController extends GetxController {
//   GlobalKey<FormState> formKey = GlobalKey<FormState>();
//   TextEditingController emailController = TextEditingController();
//   TextEditingController passwordController = TextEditingController();
//   FocusNode emailFocus = FocusNode();
//   FocusNode passwordFocus = FocusNode();

//   RxBool isLoading = false.obs;
//   RxBool isRememberMe = false.obs;

//   @override
//   void onInit() {
//     super.onInit();
//     init();
//   }

//   void init() async {
//     if (getBoolAsync(IS_REMEMBER)) {
//       emailController.text = getStringAsync(EMAIL);
//       passwordController.text = getStringAsync(PASSWORD);
//       isRememberMe.value = true;
//     }
//   }

//   Future<void> save() async {
//     // hideKeyboard(Get.context!);

//     if (formKey.currentState!.validate()) {
//       isLoading.value = true;
//       Map<String, dynamic> req = {
//         'email': emailController.text.trim(),
//         'user_type': LoginUser,
//         'password': passwordController.text.trim(),
//         'player_id': getStringAsync(PLAYER_ID).validate(),
//       };

//       try {
//         var response = await logInApi(req);
//         // updatePlayerId();
//         if (response.data!.status == statusActive) {
//           if (getBoolAsync(IS_REMEMBER)) {
//             // userStore.setUserPassword(passwordController.text.trim());
//           }
//           await getUSerDetail(Get.context!, response.data!.id);
//           // Get.offAll(() => FitnessDashboardScreen(vendorType));
//         } else {
//           // toast(languages.lblContactAdmin);
//         }
//       } catch (e) {
//         // toast(e.toString());
//       } finally {
//         isLoading.value = false;
//       }
//     }
//   }

//   // void googleLogin() async {
//   //   hideKeyboard(Get.context!);
//   //   isLoading.value = true;

//   //   try {
//   //     var user = await signInWithGoogle();
//   //     setValue(IS_SOCIAL, true);
//   //     await userStore.setUserEmail(user.email.validate());
//   //     await userStore.setUsername(user.email.validate());
//   //     await userStore.setUserImage(user.photoURL.validate());
//   //     await userStore.setDisplayName(user.displayName.validate());
//   //     await userStore.setPhoneNo(user.phoneNumber.validate());
//   //     updatePlayerId();
//   //     await getUSerDetail(Get.context!, userStore.userId);
//   //     Get.offAll(() => DashboardScreen());
//   //   } catch (e) {
//   //     toast(e.toString());
//   //   } finally {
//   //     isLoading.value = false;
//   //   }
//   // }

//   // void appleLogin() async {
//   //   hideKeyboard(Get.context!);
//   //   isLoading.value = true;

//   //   try {
//   //     await appleLogIn(Get.context!);
//   //     setValue(IS_SOCIAL, true);
//   //     if (userStore.isLoggedIn == true) {
//   //       updatePlayerId();
//   //     }
//   //   } catch (e) {
//   //     toast(e.toString());
//   //   } finally {
//   //     isLoading.value = false;
//   //   }
//   // }

//   void toggleRememberMe(bool value) async {
//     isRememberMe.value = value;
//     // await setValue(IS_REMEMBER, value);
//   }
// }
