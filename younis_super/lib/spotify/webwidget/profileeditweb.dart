// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:fuodz/banking/data/controller/account/profile_controller.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// //import 'package:provider/provider.dart';

// import '../../banking/data/model/profile/profile_response_model.dart';
// import '../pages/profile.dart';
// import '../utils/color.dart';
// import '../utils/constant.dart';
// import '../utils/sharedpre.dart';
// import '../utils/strings.dart';
// import '../utils/utils.dart';
// import '../widget/myimage.dart';
// import '../widget/mynetworkimg.dart';
// import '../widget/mytext.dart';
// import '../widget/mytextformfield.dart';

// class ProfileEditWeb extends StatefulWidget {
//   const ProfileEditWeb({super.key});

//   @override
//   State<ProfileEditWeb> createState() => _ProfileEditWebState();
// }

// class _ProfileEditWebState extends State<ProfileEditWeb> {
//   SharedPre sharePref = SharedPre();
//   final ImagePicker imagePicker = ImagePicker();
//   File? pickedImageFile;
//   String? userId, userName;
//   final nameController = TextEditingController();
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//   final bioController = TextEditingController();
//   late ProfileController profilecontroler;

//   @override
//   void initState() {
//     profilecontroler = Get.find()<ProfileController>(context, listen: false);
//     getUserData();
//     super.initState();
//   }

//   void getUserData() async {
//     profilecontroler = Get.find()<ProfileController>(context, listen: false);
//     await profilecontroler.getProfile(context);
//     profileData();
//     Future.delayed(Duration.zero).then((value) {
//       if (!mounted) return;
//       setState(() {});
//     });
//   }

//   profileData() async {
//     await profilecontroler.getProfile(context);

//     if (!profilecontroler.loading) {
//       if (profilecontroler.ProfileResponseModel.status == 200) {
//         if (profilecontroler.ProfileResponseModel.result != null) {
//           if (nameController.text.toString() == "") {
//             if ((profilecontroler.ProfileResponseModel.result?[0].userName ?? "") !=
//                 "") {
//               nameController.text =
//                   (profilecontroler.ProfileResponseModel.result?[0].fullName ?? "")
//                           .isEmpty
//                       ? (profilecontroler.ProfileResponseModel.result?[0].userName ??
//                           "")
//                       : profilecontroler.ProfileResponseModel.result?[0].fullName ?? "";
//               emailController.text =
//                   profilecontroler.ProfileResponseModel.result?[0].email ?? "";
//               passwordController.text =
//                   profilecontroler.ProfileResponseModel.result?[0].mobile ?? "";
//               bioController.text =
//                   profilecontroler.ProfileResponseModel.result?[0].bio ?? "";
//             }
//           }
//         }
//       }
//     }
//     debugPrint("nameController.text == ${nameController.text.toString()}");
//     // Future.delayed(Duration.zero).then((value) {
//     //   if (!mounted) return;
//     //   setState(() {});
//     // });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(25),
//       constraints: const BoxConstraints(
//         minWidth: 300,
//         minHeight: 0,
//         maxWidth: 350,
//       ),
//       child: SingleChildScrollView(
//           child: Consumer<ProfileController>(builder: (context, value, child) {
//         return Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Align(
//               alignment: Alignment.centerRight,
//               child: InkWell(
//                 onTap: () {
//                   Navigator.pop(context);
//                 },
//                 focusColor: white.withOpacity(0.5),
//                 child: Container(
//                   width: 30,
//                   height: 30,
//                   padding: const EdgeInsets.all(8),
//                   alignment: Alignment.centerRight,
//                   child: MyImage(
//                     fit: BoxFit.contain,
//                     imagePath: "ic_close.png",
//                     color: otherColor,
//                   ),
//                 ),
//               ),
//             ),

//             /* Profile Image */
//             Consumer<ProfileController>(
//               builder: (context, value, child) {
//                 return ClipRRect(
//                   borderRadius: BorderRadius.circular(45),
//                   clipBehavior: Clip.antiAlias,
//                   child: pickedImageFile != null
//                       ? Image.network(
//                           pickedImageFile?.path ?? "",
//                           fit: BoxFit.cover,
//                           height: 90,
//                           width: 90,
//                         )
//                       : MyNetworkImage(
//                           imageUrl: profilecontroler.ProfileResponseModel.status == 200
//                               ? profilecontroler.ProfileResponseModel.result != null
//                                   ? (profilecontroler
//                                           .ProfileResponseModel.result?[0].image ??
//                                       "")
//                                   : ""
//                               : "",
//                           fit: BoxFit.fill,
//                           imgHeight: 90,
//                           imgWidth: 90,
//                         ),
//                 );
//               },
//             ),
//             const SizedBox(height: 8),
//             InkWell(
//               onTap: () {
//                 if (Constant.userID == null) {
//                   Utils.buildWebAlertDialog(context, "login", "");
//                 } else {
//                   Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                           builder: (context) => const MyProfile(
//                                 type: 'myProfile',
//                               )));
//                 }
//               },
//               child: Container(
//                   height: 35,
//                   decoration: BoxDecoration(
//                       color: primaryDark,
//                       borderRadius: BorderRadius.circular(10)),
//                   padding: const EdgeInsets.only(left: 10, right: 10),
//                   margin: const EdgeInsets.all(5),
//                   alignment: Alignment.center,
//                   child: MyText(
//                     color: white,
//                     text: 'Profile Page',
//                     fontweight: FontWeight.w600,
//                     fontsizeWeb: 14,
//                   )),
//             ),
//             /* Change Button */
//             // Container(
//             //   height: 35,
//             //   padding: const EdgeInsets.only(left: 10, right: 10),
//             //   alignment: Alignment.center,
//             //   child: InkWell(
//             //     borderRadius: BorderRadius.circular(5),
//             //     onTap: () {
//             //       getFromGallery();
//             //     },
//             //     focusColor: white.withOpacity(0.5),
//             //     child: Container(
//             //       constraints: const BoxConstraints(
//             //         minHeight: 35,
//             //         maxWidth: 100,
//             //       ),
//             //       alignment: Alignment.center,
//             //       child: MyText(
//             //         text: "chnage",
//             //         fontsizeNormal: 16,
//             //         fontsizeWeb: 16,
//             //         multilanguage: true,
//             //         maxline: 1,
//             //         overflow: TextOverflow.ellipsis,
//             //         fontweight: FontWeight.w500,
//             //         fontstyle: FontStyle.normal,
//             //         textalign: TextAlign.center,
//             //         color: otherColor,
//             //       ),
//             //     ),
//             //   ),
//             // ),
//             const SizedBox(height: 18),

//             /* Name */
//             Container(
//               height: 35,
//               color: appBgColor,
//               padding: const EdgeInsets.only(left: 10, right: 10),
//               alignment: Alignment.center,
//               child: MyTextFormField(
//                 mHint: nameController.text,
//                 mController: nameController,
//                 mObscureText: false,
//                 mMaxLine: 1,
//                 mHintTextColor: white,
//                 mTextColor: white,
//                 mkeyboardType: TextInputType.name,
//                 mTextInputAction: TextInputAction.next,
//                 mInputBorder: InputBorder.none,
//                 mTextAlign: TextAlign.center,
//               ),
//             ),
//             const SizedBox(height: 30),
//             /* Email */
//             Container(
//               height: 35,
//               color: appBgColor,
//               padding: const EdgeInsets.only(left: 10, right: 10),
//               alignment: Alignment.center,
//               child: MyTextFormField(
//                 mHint: emailController.text,
//                 mController: emailController,
//                 mObscureText: false,
//                 mMaxLine: 1,
//                 mHintTextColor: white,
//                 mTextColor: white,
//                 mkeyboardType: TextInputType.name,
//                 mTextInputAction: TextInputAction.next,
//                 mInputBorder: InputBorder.none,
//                 mTextAlign: TextAlign.center,
//               ),
//             ),
//             const SizedBox(height: 30),
//             /* Mobile */
//             Container(
//               height: 35,
//               color: appBgColor,
//               padding: const EdgeInsets.only(left: 10, right: 10),
//               alignment: Alignment.center,
//               child: MyTextFormField(
//                 mHint: passwordController.text.toString(),
//                 mController: passwordController,
//                 mObscureText: false,
//                 mMaxLine: 1,
//                 mHintTextColor: white,
//                 mTextColor: white,
//                 mkeyboardType: TextInputType.name,
//                 mTextInputAction: TextInputAction.next,
//                 mInputBorder: InputBorder.none,
//                 mTextAlign: TextAlign.center,
//               ),
//             ),
//             const SizedBox(height: 30),
//             /* Bio */
//             Container(
//               height: 35,
//               color: appBgColor,
//               padding: const EdgeInsets.only(left: 10, right: 10),
//               alignment: Alignment.center,
//               child: MyTextFormField(
//                 mHint: bioController.text,
//                 mController: bioController,
//                 mObscureText: false,
//                 mMaxLine: 1,
//                 mHintTextColor: white,
//                 mTextColor: white,
//                 mkeyboardType: TextInputType.name,
//                 mTextInputAction: TextInputAction.next,
//                 mInputBorder: InputBorder.none,
//                 mTextAlign: TextAlign.center,
//               ),
//             ),
//             const SizedBox(height: 30),

//             /* Save */
//             Container(
//               alignment: Alignment.center,
//               constraints: const BoxConstraints(minWidth: 0, minHeight: 0),
//               child: InkWell(
//                 borderRadius: BorderRadius.circular(5),
//                 focusColor: white.withOpacity(0.5),
//                 onTap: () async {
//                   debugPrint(
//                       "nameController Name ==> ${nameController.text.toString()}");
//                   debugPrint(
//                       "pickedImageFile ==> ${pickedImageFile?.path ?? "not picked"}");
//                   if (nameController.text.toString().isEmpty) {
//                     return Utils.showSnackbar(
//                         context, "info", enterName, false);
//                   }
//                   await sharePref.save(
//                       "username", nameController.text.toString());
//                   if (pickedImageFile != null) {
//                     await profilecontroler.getImageUpload(pickedImageFile);
//                   }
//                   await profilecontroler.getUpdateProfile(
//                       nameController.text.toString(),
//                       emailController.text.toString(),
//                       emailController.text.toString(),
//                       bioController.text.toString(),
//                       pickedImageFile);
//                   if (!context.mounted) return;
//                   await profilecontroler.getProfile(context);
//                   Utils.saveUserCreds(
//                     userID:
//                         profilecontroler.profileModel.result?[0].id.toString(),
//                     userName: profilecontroler.profileModel.result?[0].fullName
//                         .toString(),
//                     userEmail: profilecontroler.profileModel.result?[0].email
//                         .toString(),
//                     userMobile: profilecontroler.profileModel.result?[0].mobile
//                         .toString(),
//                     userImage: profilecontroler.profileModel.result?[0].image
//                         .toString(),
//                     userPremium: profilecontroler.profileModel.result?[0].isBuy
//                         .toString(),
//                     userType: profilecontroler.profileModel.result?[0].type
//                         .toString(),
//                   );
//                 },
//                 child: Padding(
//                   padding: const EdgeInsets.all(2.0),
//                   child: Container(
//                     height: 35,
//                     width: MediaQuery.of(context).size.width,
//                     padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
//                     decoration: BoxDecoration(
//                       color: primaryDark,
//                       borderRadius: BorderRadius.circular(5),
//                     ),
//                     alignment: Alignment.center,
//                     child: MyText(
//                       color: white,
//                       text: "save",
//                       multilanguage: true,
//                       textalign: TextAlign.center,
//                       fontsizeNormal: 15,
//                       fontsizeWeb: 15,
//                       fontweight: FontWeight.w600,
//                       maxline: 1,
//                       overflow: TextOverflow.ellipsis,
//                       fontstyle: FontStyle.normal,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         );
//       })),
//     );
//   }

//   /// Get from gallery
//   void getFromGallery() async {
//     final XFile? pickedFile = await imagePicker.pickImage(
//       source: ImageSource.gallery,
//       maxWidth: 1000,
//       maxHeight: 1000,
//       imageQuality: 100,
//     );
//     if (pickedFile != null) {
//       setState(() {
//         pickedImageFile = File(pickedFile.path);
//         debugPrint("Gallery pickedImageFile ==> ${pickedImageFile?.path}");
//       });
//     }
//   }
// }
