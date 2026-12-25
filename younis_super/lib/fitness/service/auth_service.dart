// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// // import 'package:google_sign_in/google_sign_in.dart';
// // import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
// // import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
// // import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
// // import 'package:the_apple_sign_in/the_apple_sign_in.dart';
// // import 'package:fuodz/fitness/extensions/constants.dart';
// // import 'package:fuodz/fitness/extensions/shared_pref.dart';
// // import 'package:fuodz/fitness/extensions/system_utils.dart';
// // import 'package:fuodz/fitness/main.dart';
// // import 'package:fuodz/fitness/network/rest_api.dart';
// // import 'package:fuodz/fitness/screens/dashboard_screen.dart';
// // import 'package:fuodz/fitness/screens/verify_otp_screen.dart';
// // import 'package:fuodz/fitness/utils/app_common.dart';
// // import 'package:fuodz/fitness/utils/app_constants.dart';

// // final FirebaseAuth _auth = FirebaseAuth.instance;
// // final GoogleSignIn googleSignIn = GoogleSignIn();

// // Future<User> signInWithGoogle() async {
// //   GoogleSignInAccount? googleSignInAccount = await googleSignIn.signIn();

// //   if (googleSignInAccount != null) {
// //     final GoogleSignInAuthentication googleSignInAuthentication = await googleSignInAccount.authentication;

// //     final AuthCredential credential = GoogleAuthProvider.credential(
// //       accessToken: googleSignInAuthentication.accessToken,
// //       idToken: googleSignInAuthentication.idToken,
// //     );

// //     final UserCredential authResult = await _auth.signInWithCredential(credential);
// //     final User user = authResult.user!;

// //     assert(!user.isAnonymous);
// //     //assert(await user.getIdToken() != null);

// //     final User currentUser = _auth.currentUser!;
// //     assert(user.uid == currentUser.uid);

// //     signOutGoogle();

// //     String firstName = '';
// //     String lastName = '';

// //     if (currentUser.displayName.validate().split(' ').length >= 1) firstName = currentUser.displayName.splitBefore(' ');
// //     if (currentUser.displayName.validate().split(' ').length >= 2) lastName = currentUser.displayName.splitAfter(' ');

// //     await userStore.setUserImage(currentUser.photoURL.validate());

// //     Map req = {
// //       "email": currentUser.email,
// //       "username": currentUser.email,
// //       "first_name": firstName,
// //       "last_name": lastName,
// //       "login_type": LoginTypeGoogle,
// //       "user_type": LoginUser,
// //       'status': statusActive,
// //       'player_id': getStringAsync(PLAYER_ID).validate(),
// //       "accessToken": googleSignInAuthentication.accessToken,
// //       if (!currentUser.phoneNumber.isEmptyOrNull) "phone_number": currentUser.phoneNumber.validate(),
// //     };

// //     return await socialLogInApi(req).then((value) async {
// //       await userStore.setToken(value.data!.apiToken.validate());
// //       await userStore.setUserID(value.data!.id.validate());
// //       await userStore.setFirstName(value.data!.firstName.validate());
// //       await userStore.setLastName(value.data!.lastName.validate());
// //       await userStore.setGender(value.data!.gender.validate());
// //       await userStore.setLogin(true);

// //       return currentUser;
// //     }).catchError((e) {
// //       log("e->" + e);
// //       throw e;
// //     });
// //   } else {
// //     throw errorSomethingWentWrong;
// //   }
// // }

// // Future<void> signOutGoogle() async {
// //   await googleSignIn.signOut();
// // }

// // Future<void> loginWithOTP(BuildContext context, String phoneNumber, String mobileNo) async {
// //   // appStore.setLoading(true);
// //   return await _auth.verifyPhoneNumber(
// //     phoneNumber: phoneNumber,
// //     verificationCompleted: (PhoneAuthCredential credential) async {},
// //     verificationFailed: (FirebaseAuthException e) {
// //       // appStore.setLoading(false);
// //       if (e.code == 'invalid-phone-number') {
// //         toast('The provided phone number is not valid.');
// //         throw 'The provided phone number is not valid.';
// //       } else {
// //         toast(e.toString());
// //         throw e.toString();
// //       }
// //     },
// //     timeout: Duration(minutes: 1),
// //     codeSent: (String verificationId, int? resendToken) async {
// //       finish(context);
// //       VerifyOTPScreen(
// //         verificationId: verificationId,
// //         isCodeSent: true,
// //         phoneNumber: phoneNumber,
// //         mobileNo: mobileNo,
// //       ).launch(context);
// //     },
// //     codeAutoRetrievalTimeout: (String verificationId) {
// //       //
// //     },
// //   );
// // }

// // Future<void> appleLogIn(BuildContext context) async {
// //   if (await TheAppleSignIn.isAvailable()) {
// //     final AuthorizationResult result = await TheAppleSignIn.performRequests([
// //       AppleIdRequest(requestedScopes: [Scope.email, Scope.fullName])
// //     ]);
// //     switch (result.status) {
// //       case AuthorizationStatus.authorized:
// //         log("Result: $result"); //All the required credentials
// //         if (result.credential!.email == null) {
// //           saveAppleDataWithoutEmail(result, String.fromCharCodes(result.credential!.authorizationCode!), context);
// //         } else {
// //           saveAppleData(result, context);
// //         }
// //         break;
// //       case AuthorizationStatus.error:
// //         log("Sign in failed: ${result.error!.localizedDescription}");
// //         break;
// //       case AuthorizationStatus.cancelled:
// //         log('User cancelled');
// //         break;
// //     }
// //   } else {
// //     toast('Apple SignIn is not available for your device');
// //   }
// // }

// // saveAppleData(result, BuildContext context) async {
// //   await setValue('appleEmail', result.credential.email);
// //   await setValue('appleGivenName', result.credential.fullName.givenName);
// //   await setValue('appleFamilyName', result.credential.fullName.familyName);

// //   log('Email:- ${getStringAsync('appleEmail')}');
// //   log('appleGivenName:- ${getStringAsync('appleGivenName')}');
// //   log('appleFamilyName:- ${getStringAsync('appleFamilyName')}');

// //   var req = {
// //     'email': result.credential!.email.toString().validate(),
// //     "username": result.credential!.email.toString().validate(),
// //     'first_name': result.credential!.fullName!.givenName.toString().validate(),
// //     'last_name': result.credential!.fullName!.familyName.toString().validate(),
// //     "user_type": LoginUser,
// //     'status': statusActive,
// //     'player_id': getStringAsync(PLAYER_ID).toString().validate(),
// //     'accessToken': String.fromCharCodes(result.credential!.authorizationCode!),
// //     // 'photoURL': '',
// //     'login_type': LoginTypeApple,
// //   };
// //   socialLogin(req, context);
// // }

// // void socialLogin(req, BuildContext context) async {
// //   // appStore.setLoading(true);
// //   return await socialLogInApi(req).then((res) async {
// //     // appStore.setLoading(false);
// //     await userStore.setUserID(res.data!.id.validate());
// //     await userStore.setFirstName(res.data!.firstName.validate());
// //     await userStore.setLastName(res.data!.lastName.validate());
// //     await userStore.setGender(res.data!.gender.validate());
// //     await userStore.setToken(res.data!.apiToken.validate());
// //     await userStore.setLogin(true);
// //     await userStore.setUserEmail(res.data!.email.validate());
// //     await userStore.setUsername(res.data!.email.validate());
// //     await userStore.setUserImage(res.data!.profileImage.validate());
// //     await userStore.setDisplayName(res.data!.displayName.validate());
// //     await userStore.setPhoneNo(res.data!.phoneNumber.validate());
// //     getUSerDetail(context, res.data!.id.validate()).then((value) {
// //       DashboardScreen().launch(context, isNewTask: true);
// //     }).catchError((e) {
// //       print("error=>" + e.toString());
// //     });
// //   }).catchError((error) {
// //     // appStore.setLoading(false);
// //     toast(error.toString());
// //   });
// // }

// // Future deleteUser() async {
// //   if (FirebaseAuth.instance.currentUser != null) {
// //     FirebaseAuth.instance.currentUser!.delete();
// //     await FirebaseAuth.instance.signOut();
// //   }
// // }

// // Future<void> saveAppleDataWithoutEmail(AuthorizationResult result, String? accessToken, BuildContext context) async {
// //   var req = {
// //     'email': getStringAsync('appleEmail'),
// //     "username": getStringAsync('appleEmail'),
// //     'first_name': getStringAsync('appleGivenName'),
// //     'last_name': getStringAsync('appleFamilyName'),
// //     "user_type": LoginUser,
// //     'status': statusActive,
// //     'player_id': getStringAsync(PLAYER_ID).validate(),
// //     'accessToken': accessToken,
// //     // 'photoURL': '',
// //     'login_type': LoginTypeApple,
// //   };

// //   return await socialLogInApi(req).then((value) async {
// //     await userStore.setUserID(value.data!.id.validate());
// //     await userStore.setFirstName(value.data!.firstName.validate());
// //     await userStore.setLastName(value.data!.lastName.validate());
// //     await userStore.setGender(value.data!.gender.validate());
// //     await userStore.setLogin(true);
// //     await userStore.setToken(value.data!.apiToken.validate());
// //     await userStore.setUserEmail(value.data!.email.validate());
// //     await userStore.setUsername(value.data!.email.validate());
// //     await userStore.setUserImage(value.data!.profileImage.validate());
// //     await userStore.setDisplayName(value.data!.displayName.validate());
// //     await userStore.setPhoneNo(value.data!.phoneNumber.validate());
// //     getUSerDetail(context, value.data!.id.validate()).then((value) {
// //       DashboardScreen().launch(context, isNewTask: true);
// //     }).catchError((e) {
// //       print("error=>" + e.toString());
// //     });
// //   }).catchError((e) {
// //     log("e->" + e);
// //     throw e;
// //   });
// // }

// // Future deleteUserFirebase() async {
// //   if (FirebaseAuth.instance.currentUser != null) {
// //     FirebaseAuth.instance.currentUser!.delete();
// //     await FirebaseAuth.instance.signOut();
// //   }
// // }

// // Future<void> logout(BuildContext context, {Function? onLogout}) async {
// //   await removeKey(IS_LOGIN);
// //   await removeKey(USER_ID);
// //   await removeKey(FIRSTNAME);
// //   await removeKey(LASTNAME);
// //   await removeKey(USER_PROFILE_IMG);
// //   await removeKey(DISPLAY_NAME);
// //   await removeKey(PHONE_NUMBER);
// //   await removeKey(GENDER);
// //   await removeKey(AGE);
// //   await removeKey(HEIGHT);
// //   await removeKey(HEIGHT_UNIT);
// //   await removeKey(IS_OTP);
// //   await removeKey(IS_SOCIAL);
// //   await removeKey(WEIGHT);
// //   await removeKey(WEIGHT_UNIT);
// //   userStore.clearUserData();
// //   if (getBoolAsync(IS_SOCIAL) || !getBoolAsync(IS_REMEMBER) || getBoolAsync(IS_OTP) == true) {
// //     await removeKey(PASSWORD);
// //     await removeKey(EMAIL);
// //   }
// //   userStore.setLogin(false);
// //   onLogout?.call();
// // }



// import 'dart:developer';

// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:fuodz/fitness/extensions/extension_util/int_extensions.dart';
// import 'package:fuodz/fitness/extensions/extension_util/string_extensions.dart';
// import 'package:fuodz/fitness/extensions/shared_pref.dart';
// import 'package:fuodz/fitness/screens/dashboard_screen.dart';
// import 'package:fuodz/fitness/screens/verify_otp_screen.dart';
// import 'package:fuodz/fitness/utils/app_common.dart';
// import 'package:fuodz/fitness/network/rest_api.dart';

// final FirebaseAuth _auth = FirebaseAuth.instance;
// final GoogleSignIn googleSignIn = GoogleSignIn();

// Future<User> signInWithGoogle() async {
//   try {
//     GoogleSignInAccount? googleSignInAccount = await googleSignIn.signIn();

//     if (googleSignInAccount == null) {
//       throw 'Google sign-in aborted';
//     }

//     final GoogleSignInAuthentication googleSignInAuthentication = await googleSignInAccount.authentication;

//     final AuthCredential credential = GoogleAuthProvider.credential(
//       accessToken: googleSignInAuthentication.accessToken,
//       idToken: googleSignInAuthentication.idToken,
//     );

//     final UserCredential authResult = await _auth.signInWithCredential(credential);
//     final User user = authResult.user!;

//     assert(!user.isAnonymous);
//     assert(user.uid == _auth.currentUser!.uid);

//     // Extract user info
//     String firstName = '';
//     String lastName = '';

//     if (user.displayName?.split(' ').length >= 1) {
//       firstName = user.displayName!.split(' ').first;
//     }
//     if (user.displayName?.split(' ').length >= 2) {
//       lastName = user.displayName!.split(' ').last;
//     }

//     await serStore.setUserImage(user.photoURL.validate());

//     Map req = {
//       "email": user.email,
//       "username": user.email,
//       "first_name": firstName,
//       "last_name": lastName,
//       "login_type": LoginTypeGoogle,
//       "user_type": LoginUser,
//       'status': statusActive,
//       'player_id': getStringAsync(PLAYER_ID).validate(),
//       "accessToken": googleSignInAuthentication.accessToken,
//       if (!user.phoneNumber.isEmptyOrNull) "phone_number": user.phoneNumber.validate(),
//     };

//   //   return await socialLogInApi(req).then((value) async {
//   //     await userStore.setToken(value.data!.apiToken.validate());
//   //     await userStore.setUserID(value.data!.id.validate());
//   //     await userStore.setFirstName(value.data!.firstName.validate());
//   //     await userStore.setLastName(value.data!.lastName.validate());
//   //     await userStore.setGender(value.data!.gender.validate());
//   //     await userStore.setLogin(true);

//   //     return user;
//   //   });
//   // } catch (e) {
//   //   log("Error signing in with Google: $e");
//   //   throw e;
//   // }
// }

// Future<void> signOutGoogle() async {
//   await googleSignIn.signOut();
// }

// Future<void> loginWithOTP(BuildContext context, String phoneNumber, String mobileNo) async {
//   try {
//     return await _auth.verifyPhoneNumber(
//       phoneNumber: phoneNumber,
//       verificationCompleted: (PhoneAuthCredential credential) async {
//         // Sign in the user with the credential
//         await _auth.signInWithCredential(credential);
//         // Navigate to the dashboard or appropriate screen after successful login
//       },
//       verificationFailed: (FirebaseAuthException e) {
//         if (e.code == 'invalid-phone-number') {
//           toast('The provided phone number is not valid.');
//           throw 'The provided phone number is not valid.';
//         } else {
//           toast(e.message);
//           // throw e.message;
//         }
//       },
//       timeout: Duration(minutes: 1),
//       codeSent: (String verificationId, int? resendToken) async {
//         // finish(context);
//         // VerifyOTPScreen(
//         //   verificationId: verificationId,
//         //   isCodeSent: true,
//         //   phoneNumber: phoneNumber,
//         //   mobileNo: mobileNo,
//         // ).launch(context);
//       },
//       codeAutoRetrievalTimeout: (String verificationId) {
//         // Handle timeout
//       },
//     );
//   } catch (e) {
//     log("Error in loginWithOTP: $e");
//     throw e;
//   }
// }

// // Add similar error handling and logging for the rest of your methods...

