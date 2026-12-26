// // ignore_for_file: deprecated_member_use

// import 'package:fuodz/fundraising/routes/routes.dart';
// import 'package:fuodz/fundraising/widgets/buttons/primary_button_widget.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:fuodz/services/auth.service.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../../utils/assets.dart';
// import '../../../utils/custom_color.dart';
// import '../../../utils/custom_style.dart';
// import '../../../utils/dimensions.dart';
// import '../../../utils/size.dart';
// import '../../../utils/strings.dart';
// import '../../../widgets/others/svg_icon.dart';
// import 'package:url_launcher/url_launcher.dart';

// class CustomDrawer extends StatelessWidget {
//   CustomDrawer({Key? key}) : super(key: key);
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Drawer(
//         width: MediaQuery.of(context).size.width / 1.35,
//         shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.only(
//           topRight: Radius.circular(
//             Dimensions.radius * 2,
//           ),
//         )),
//         backgroundColor: CustomColor.primaryBackgroundColor,
//         child: Stack(
//           alignment: Alignment.topRight,
//           clipBehavior: Clip.none,
//           children: [
//             _closeDrawerButtonWidget(context),
//             Padding(
//               padding: EdgeInsets.only(top: Dimensions.heightSize * 3),
//               child: ListView(
//                 physics: BouncingScrollPhysics(),
//                 children: [
//                   _userInformationWidget(context),
//                   _drawerWidget(context),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   _closeDrawerButtonWidget(BuildContext context) {
//     return IconButton(
//       icon: SvgIcon(
//         asset: Assets.cross,
//         height: 14,
//         width: 14,
//         color: CustomColor.textColor.withOpacity(0.4),
//       ),
//       onPressed: () {
//         Get.back();
//       },
//     );
//   }

//   _userInformationWidget(BuildContext context) {
//     return Column(
//       crossAxisAlignment: crossStart,
//       children: [
//         _userImage(context),
//         _divider(context),
//       ],
//     );
//   }

//   _userImage(BuildContext context) {
//     return AuthServices.authenticated()
//         ? Column(
//             children: [
//               Container(
//                 margin: EdgeInsets.only(
//                   top: Dimensions.marginSize * 1.5,
//                   left: Dimensions.marginSize,
//                 ),
//                 child: CircleAvatar(
//                   radius: Dimensions.radius * 5.7,
//                   backgroundColor: CustomColor.primaryColor,
//                   child: CircleAvatar(
//                     backgroundColor: CustomColor.secondaryColor,
//                     radius: Dimensions.radius * 5.4,
//                     child: ClipOval(
//                       child: FadeInImage(
//                         height: double.infinity,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                         image: NetworkImage(
//                           AuthServices.currentUser!.photo,
//                         ),
//                         placeholder: const AssetImage(Assets.profilePng),
//                         imageErrorBuilder: (context, error, stackTrace) {
//                           return Image.asset(
//                             Assets.profilePng,
//                             height: double.infinity,
//                             width: double.infinity,
//                             fit: BoxFit.cover,
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               Container(
//                 margin: EdgeInsets.only(
//                   left: Dimensions.marginSize,
//                   top: Dimensions.marginSize * 0.8,
//                   bottom: Dimensions.marginSize * 0.5,
//                 ),
//                 child: Column(
//                   children: [
//                     Text(
//                       AuthServices.currentUser!.name,
//                       style: GoogleFonts.nunito(
//                         fontSize: Dimensions.defaultTextSize,
//                         fontWeight: FontWeight.w600,
//                         color: CustomColor.primaryColor,
//                       ),
//                     ),
//                     addVerticalSpace(Dimensions.heightSize * 0.5),
//                     Text(
//                       AuthServices.currentUser!.email,
//                       style: CustomStyle.defaultSubTitleStyle,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           )
//         : Center(
//             child: Container(
//               margin:
//                   EdgeInsets.symmetric(horizontal: Dimensions.marginSize * 2),
//               child: PrimaryButtonWidget(
//                   text: Strings.signUp,
//                   onPressed: () {
//                     // Get.offAllNamed(Routes.signUpScreen);
//                   }),
//             ),
//           );
//   }

//   _divider(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.only(
//           left: Dimensions.marginSize,
//           right: Dimensions.marginSize * 1.2,
//           top: Dimensions.marginSize * 0.2,
//           bottom: Dimensions.marginSize * 0.6),
//       child: Divider(
//         thickness: 2,
//         color: CustomColor.primaryTextColor.withOpacity(0.06),
//       ),
//     );
//   }

//   //drawer utils

//   _drawerWidget(BuildContext context) {
//     return Column(
//       children: [
//         //! admoney

//         AuthServices.authenticated()
//             ? InkWell(
//                 child: Padding(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
//                   child: Row(
//                     crossAxisAlignment: crossStart,
//                     mainAxisAlignment: mainStart,
//                     children: [
//                       Icon(
//                         Icons.wallet,
//                         size: 23,
//                         color: CustomColor.primaryTextColor.withOpacity(0.6),
//                       ),
//                       addHorizontalSpace(Dimensions.widthSize),
//                       Text(
//                         Strings.wallet,
//                         style: GoogleFonts.nunito(
//                           fontSize: Dimensions.mediumTextSize * 1.06,
//                           fontWeight: FontWeight.w500,
//                           color: CustomColor.primaryTextColor.withOpacity(0.6),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 onTap: () {
//                   Get.toNamed(Routes.addfundWalletScreen);
//                 },
//               )
//             : Container(),

//         //profile
//         AuthServices.authenticated()
//             ? InkWell(
//                 child: Padding(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
//                   child: Row(
//                     crossAxisAlignment: crossStart,
//                     mainAxisAlignment: mainStart,
//                     children: [
//                       SvgPicture.asset(
//                         Assets.profile,
//                         height: 22,
//                         width: 22,
//                         color: CustomColor.primaryTextColor.withOpacity(0.6),
//                       ),
//                       addHorizontalSpace(Dimensions.widthSize),
//                       Text(
//                         Strings.profile,
//                         style: GoogleFonts.nunito(
//                           fontSize: Dimensions.mediumTextSize * 1.06,
//                           fontWeight: FontWeight.w500,
//                           color: CustomColor.primaryTextColor.withOpacity(0.6),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 onTap: () {
//                   // Get.toNamed(Routes.profileScreen);
//                 },
//               )
//             : Container(),

//         //campaign
//         InkWell(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
//             child: Row(
//               crossAxisAlignment: crossStart,
//               mainAxisAlignment: mainStart,
//               children: [
//                 SvgPicture.asset(
//                   Assets.campaign,
//                   height: 22,
//                   width: 22,
//                   color: CustomColor.primaryTextColor.withOpacity(0.6),
//                 ),
//                 addHorizontalSpace(Dimensions.widthSize),
//                 Text(
//                   Strings.campaigns,
//                   style: GoogleFonts.nunito(
//                     fontSize: Dimensions.mediumTextSize * 1.06,
//                     fontWeight: FontWeight.w500,
//                     color: CustomColor.primaryTextColor.withOpacity(0.6),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           onTap: () {
//             Get.toNamed(Routes.campaignsScreen);
//           },
//         ),
// //! events
//         AuthServices.authenticated()
//             ? InkWell(
//                 child: Padding(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
//                   child: Row(
//                     crossAxisAlignment: crossStart,
//                     mainAxisAlignment: mainStart,
//                     children: [
//                       SvgPicture.asset(
//                         Assets.events,
//                         height: 22,
//                         width: 22,
//                         color: CustomColor.primaryTextColor.withOpacity(0.6),
//                       ),
//                       addHorizontalSpace(Dimensions.widthSize),
//                       Text(
//                         Strings.events,
//                         style: GoogleFonts.nunito(
//                           fontSize: Dimensions.mediumTextSize * 1.06,
//                           fontWeight: FontWeight.w500,
//                           color: CustomColor.primaryTextColor.withOpacity(0.6),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 onTap: () {
//                   Get.toNamed(Routes.eventsScreen);
//                 },
//               )
//             : Container(),

//         //! donate history
//         AuthServices.authenticated()
//             ? InkWell(
//                 child: Padding(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
//                   child: Row(
//                     crossAxisAlignment: crossStart,
//                     mainAxisAlignment: mainStart,
//                     children: [
//                       SvgPicture.asset(
//                         Assets.donaete,
//                         height: 22,
//                         width: 22,
//                         color: CustomColor.primaryTextColor.withOpacity(0.6),
//                       ),
//                       addHorizontalSpace(Dimensions.widthSize),
//                       Text(
//                         Strings.donateHistory,
//                         style: GoogleFonts.nunito(
//                           fontSize: Dimensions.mediumTextSize * 1.06,
//                           fontWeight: FontWeight.w500,
//                           color: CustomColor.primaryTextColor.withOpacity(0.6),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 onTap: () {
//                   Get.toNamed(Routes.donateHistoryScreen);
//                 },
//               )
//             : Container(),

//         //!
//         //  AuthServices.authenticated()
//         //     ? InkWell(
//         //         child: Padding(
//         //           padding:
//         //               const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
//         //           child: Row(
//         //             crossAxisAlignment: crossStart,
//         //             mainAxisAlignment: mainStart,
//         //             children: [
//         //               SvgPicture.asset(
//         //                 Assets.language,
//         //                 height: 22,
//         //                 width: 22,
//         //                 color: CustomColor.primaryTextColor.withOpacity(0.6),
//         //               ),
//         //               addHorizontalSpace(Dimensions.widthSize),
//         //               Text(
//         //                 Strings.changeLanguage,
//         //                 style: GoogleFonts.nunito(
//         //                   fontSize: Dimensions.mediumTextSize * 1.06,
//         //                   fontWeight: FontWeight.w500,
//         //                   color: CustomColor.primaryTextColor.withOpacity(0.6),
//         //                 ),
//         //               ),
//         //             ],
//         //           ),
//         //         ),
//         //         onTap: () {
//         //           Get.toNamed(Routes.changeLanguageScreen);
//         //         },
//         //       )
//         //     : Container(),

//         //
//         AuthServices.authenticated()
//             ? InkWell(
//                 child: Padding(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
//                   child: Row(
//                     crossAxisAlignment: crossStart,
//                     mainAxisAlignment: mainStart,
//                     children: [
//                       SvgPicture.asset(
//                         Assets.password,
//                         height: 22,
//                         width: 22,
//                         color: CustomColor.primaryTextColor.withOpacity(0.6),
//                       ),
//                       addHorizontalSpace(Dimensions.widthSize),
//                       Text(
//                         Strings.changePassword,
//                         style: GoogleFonts.nunito(
//                           fontSize: Dimensions.mediumTextSize * 1.06,
//                           fontWeight: FontWeight.w500,
//                           color: CustomColor.primaryTextColor.withOpacity(0.6),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 onTap: () {
//                   // Get.toNamed(Routes.changePasswordScreen);
//                 },
//               )
//             : Container(),

//         //about us
//         InkWell(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
//             child: Row(
//               crossAxisAlignment: crossStart,
//               mainAxisAlignment: mainStart,
//               children: [
//                 SvgPicture.asset(
//                   Assets.aboutUS,
//                   height: 22,
//                   width: 22,
//                   color: CustomColor.primaryTextColor.withOpacity(0.6),
//                 ),
//                 addHorizontalSpace(Dimensions.widthSize),
//                 Text(
//                   Strings.aboutUS,
//                   style: GoogleFonts.nunito(
//                     fontSize: Dimensions.mediumTextSize * 1.06,
//                     fontWeight: FontWeight.w500,
//                     color: CustomColor.primaryTextColor.withOpacity(0.6),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           onTap: () {
//             // Get.toNamed(Routes.aboutUsScreen);
//           },
//         ),

//         //privacy policy
//         InkWell(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 42, vertical: 12),
//             child: Row(
//               crossAxisAlignment: crossStart,
//               mainAxisAlignment: mainStart,
//               children: [
//                 SvgPicture.asset(
//                   Assets.privacyPolicy,
//                   height: 22,
//                   width: 22,
//                   color: CustomColor.primaryTextColor.withOpacity(0.6),
//                 ),
//                 addHorizontalSpace(Dimensions.widthSize),
//                 Text(
//                   Strings.privacyPolicy,
//                   style: GoogleFonts.nunito(
//                     fontSize: Dimensions.mediumTextSize * 1.06,
//                     fontWeight: FontWeight.w500,
//                     color: CustomColor.primaryTextColor.withOpacity(0.6),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           onTap: () {
//             launch(
//               "https://sohag.appdevs.net/fuodz/fundraising/page/privacy-policy",
//             );
//           },
//         )
//       ],
//     );
//   }
// }
