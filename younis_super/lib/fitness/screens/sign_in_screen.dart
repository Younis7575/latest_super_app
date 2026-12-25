// import 'dart:convert';
// import 'package:fuodz/fitness/network/rest_api.dart';
// import 'package:fuodz/fitness/utils/app_config.dart';
// import 'package:http/http.dart' as http;
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fuodz/client/models/vendor.dart';
// import 'package:fuodz/constants/ui_data/ui_color.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'package:fuodz/fitness/extensions/app_button.dart';
// import 'package:fuodz/fitness/extensions/app_text_field.dart';
// import 'package:fuodz/fitness/screens/dashboard_screen.dart';
// import 'package:fuodz/fitness/screens/forgot_pwd_screen.dart';
// import 'package:fuodz/fitness/screens/sign_up_screen.dart';
// import 'package:fuodz/fitness/screens/otp_screen.dart';
// import '../../client/models/vendor_type.dart';
// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'package:fuodz/fitness/extensions/app_button.dart';
// import 'package:fuodz/fitness/extensions/app_text_field.dart';
// import 'package:fuodz/fitness/screens/dashboard_screen.dart';
// import 'package:fuodz/fitness/screens/forgot_pwd_screen.dart';
// import 'package:fuodz/fitness/screens/sign_up_screen.dart';
// import 'package:fuodz/fitness/screens/otp_screen.dart';
// import 'package:firebase_auth/firebase_auth.dart'; // Make sure to import Firebase Auth

// class LoginController extends GetxController {
//   RxBool isLoading = false.obs;
//   TextEditingController emailController = TextEditingController();
//   TextEditingController passwordController = TextEditingController();
//   RxBool isRememberMe = false.obs;

//   final FirebaseAuth _auth = FirebaseAuth.instance;

// Future<void> login(String email, String password) async {
//     try {
//       // Debug print to verify email and password
//       print("Email: $email");
//       print("Password: $password");

//       // Attempt to sign in
//       UserCredential userCredential = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );

//       // Print the token for debugging
//       String? token = await userCredential.user?.getIdToken();
//       print("Token: $token");

//       // Navigate to the next screen or show success message
//       Get.snackbar("Success", "Logged in successfully");
//     } catch (e) {
//       // Handle errors
//       print("Login error: $e");
//       Get.snackbar("Login Error", e.toString());
//     }
//   }


//   void toggleRememberMe(bool value) {
//     isRememberMe.value = value;
//   }
// }


// // class FitnessLoginScreen extends StatefulWidget {
// //   const FitnessLoginScreen(this.vendorType, {Key? key}) : super(key: key);

// //   final VendorType vendorType;
// //   @override
// //   State<FitnessLoginScreen> createState() => _FitnessLoginScreenState();
// // }

// // class _FitnessLoginScreenState extends State<FitnessLoginScreen> {

// // final TextEditingController emailController = TextEditingController();
// // final TextEditingController passwordController = TextEditingController();
// //   final loginController = Get.put(LoginController());

// //   @override
// //   Widget build(BuildContext context) {
// //     return AnnotatedRegion<SystemUiOverlayStyle>(
// //       value: SystemUiOverlayStyle(
// //         statusBarColor: Colors.transparent,
// //         statusBarIconBrightness: Brightness.dark,
// //         systemNavigationBarIconBrightness: Brightness.dark,
// //       ),
// //       child: Scaffold(
// //         backgroundColor: PaintColor.bgColor,
// //         appBar: AppBar(),
// //         body: Obx(() {
// //           return Stack(
// //             children: [
// //               SingleChildScrollView(
// //                 padding: EdgeInsets.only(
// //                     top: MediaQuery.of(context).padding.top + 16),
// //                 child: Form(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text("Login",
// //                               style: TextStyle(
// //                                   fontSize: 18, fontWeight: FontWeight.bold))
// //                           .paddingSymmetric(horizontal: 16),
// //                       SizedBox(height: 20),
// //                       Text("Email", style: TextStyle(color: Colors.grey)),
// //                       AppTextField(
// //                         controller: loginController.emailController,
// //                         textFieldType: TextFieldType.EMAIL,
// //                         isValidationRequired: true,
// //                       ),
// //                       SizedBox(height: 16),
// //                       Text("Password", style: TextStyle(color: Colors.grey)),
// //                       AppTextField(
// //                         controller: loginController.passwordController,
// //                         textFieldType: TextFieldType.PASSWORD,
// //                       ),
// //                       Row(
// //                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                         children: [
// //                           Row(
// //                             children: [
// //                               Checkbox(
// //                                 value: loginController.isRememberMe.value,
// //                                 onChanged: (bool? value) {
// //                                   loginController.toggleRememberMe(value!);
// //                                 },
// //                               ),
// //                               Text("Remember Me",
// //                                   style: TextStyle(color: primaryColor)),
// //                             ],
// //                           ),
// //                           GestureDetector(
// //                             onTap: () {
// //                               // ForgotPwdScreen().launch(context);
// //                             },
// //                             child: Text("Forgot Password?",
// //                                 style: TextStyle(color: primaryColor)),
// //                           ),
// //                         ],
// //                       ),
// //                       SizedBox(height: 60),
// //                       AppButton(
// //                         text: "Login",
// //                         width: double.infinity,
// //                         color: primaryColor,
// //                        onTap: () {
// //   String email = emailController.text.trim();
// //   String password = passwordController.text.trim();

// //   // Call the login function with email and password
// //   loginController.login(email, password);
// // },
// //                       ).paddingSymmetric(horizontal: 16),
// //                       SizedBox(height: 24),
// //                       Row(
// //                         mainAxisAlignment: MainAxisAlignment.center,
// //                         children: [
// //                           Text("New User?"),
// //                           GestureDetector(
// //                             onTap: () {
// //                               // SignUpScreen().launch(context);
// //                             },
// //                             child: Text(" Register Now",
// //                                 style: TextStyle(color: primaryColor)),
// //                           ),
// //                         ],
// //                       ),
// //                       SizedBox(height: 24),
// //                     ],
// //                   ).paddingSymmetric(horizontal: 16),
// //                 ),
// //               ),
// //               if (loginController.isLoading.value)
// //                 Center(child: CircularProgressIndicator())
// //             ],
// //           );
// //         }),
// //       ),
// //     );
// //   }
// // }
 

// class FitnessLoginScreen extends StatefulWidget {
//   const FitnessLoginScreen(this.vendorType, {Key? key}) : super(key: key);

//    final VendorType vendorType;
//   @override
//   State<FitnessLoginScreen> createState() => _FitnessLoginScreenState();
// }

// class _FitnessLoginScreenState extends State<FitnessLoginScreen> {
//   final TextEditingController emailController = TextEditingController();

//   final TextEditingController passwordController = TextEditingController();

//   final LoginController loginController = Get.put(LoginController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Login')),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             TextField(
//               controller: emailController,
//               decoration: InputDecoration(labelText: 'Email'),
//               keyboardType: TextInputType.emailAddress,
//             ),
//             TextField(
//               controller: passwordController,
//               decoration: InputDecoration(labelText: 'Password'),
//               obscureText: true,
//             ),
//             SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () {
//                 String email = emailController.text.trim();
//                 String password = passwordController.text.trim();

//                 // Validate input
//                 if (email.isEmpty) {
//                   Get.snackbar("Error", "Email cannot be empty");
//                   return;
//                 }
//                 if (password.isEmpty) {
//                   Get.snackbar("Error", "Password cannot be empty");
//                   return;
//                 }

//                 // Call the login function with email and password
//                 loginController.login(email, password);
//               },
//               child: Text('Login'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
