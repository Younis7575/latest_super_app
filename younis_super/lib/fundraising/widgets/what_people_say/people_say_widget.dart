// import 'package:fuodz/fundraising/backend/local_storage/local_storage.dart';
// import 'package:flutter/material.dart';
// import 'package:fuodz/services/auth.service.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../utils/assets.dart';
// import '../../utils/custom_color.dart';
// import '../../utils/dimensions.dart';
// import '../../utils/strings.dart';
// import '../../controller/dashboard/dashbaord_controller.dart';
// import '../../utils/custom_style.dart';
// import '../../utils/size.dart';

// class WhatPeopleSay extends StatelessWidget {
//   final bool? review;
//   WhatPeopleSay({Key? key, this.review = false}) : super(key: key);
//   final controller = Get.put(FundraisingDashboardController());
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: crossStart,
//       children: [
//         Padding(
//           padding: EdgeInsets.only(
//               top: Dimensions.defaultPaddingSize * 0.4,
//               left: Dimensions.defaultPaddingSize * 0.3),
//           child: Text(
//             review == false ? Strings.whatPeopleSay : Strings.whatPeopleSay,
//             style: CustomStyle.defaultTitleStyle,
//           ),
//         ),
//         // SizedBox(
//         //   height: MediaQuery.of(context).size.height * 0.47,
//         //   child: ListView.builder(
//         //     physics: const BouncingScrollPhysics(),
//         //     itemCount: controller.dashbaordModel.data.testimonials.data.length,
//         //     scrollDirection: Axis.horizontal,
//         //     itemBuilder: (BuildContext context, int index) {
//         //       return _whatPeopleSayWidget(context, index);
//         //     },
//         //   ),
//         // ),
//       ],
//     );
//   }

//   _whatPeopleSayWidget(BuildContext context, int index) {
//     return Container(
//       height: 390,
//       width: 340,
//       margin: EdgeInsets.only(left: 8, right: 8, top: 8, bottom: 30),
//       padding: const EdgeInsets.only(left: 8, right: 8, top: 8, bottom: 10),
//       decoration: BoxDecoration(
//         border: Border.all(color: CustomColor.secondaryColor.withOpacity(0.50)),
//         borderRadius: BorderRadius.circular(Dimensions.radius * 1.5),
//         image: const DecorationImage(
//           image: AssetImage(Assets.review),
//           alignment: Alignment.bottomCenter,
//         ),
//       ),
//       // child: Column(
//       //   crossAxisAlignment: crossCenter,
//       //   children: [
//       //     Container(
//       //       margin:
//       //           EdgeInsets.symmetric(vertical: Dimensions.defaultPaddingSize),
//       //       child: CircleAvatar(
//       //         backgroundColor: CustomColor.whiteColor,
//       //         radius: 45,
//       //         backgroundImage: NetworkImage(
//       //           "https://sohag.appdevs.net/fuodz/fundraising/public/frontend/images/site-${controller.dashbaordModel.data.testimonials.data[index].image}",
//       //         ),
//       //       ),
//       //     ),
//       //     Image.asset(
//       //       Assets.reviewIcon,
//       //       height: Dimensions.heightSize * 2,
//       //       width: Dimensions.widthSize * 3,
//       //       color: CustomColor.primaryColor,
//       //     ),
//       //     Container(
//       //       margin: EdgeInsets.symmetric(vertical: Dimensions.marginSize),
//       //       child: Text(
//       //         controller.dashbaordModel.data.testimonials.data[index].details,
//       //         textAlign: TextAlign.center,
//       //         maxLines: 4,
//       //         style: GoogleFonts.nunito(
//       //           color: CustomColor.textColor,
//       //           fontSize: Dimensions.extraSmallTextSize,
//       //           fontWeight: FontWeight.w500,
//       //         ),
//       //       ),
//       //     ),
//       //     Text(controller.dashbaordModel.data.testimonials.data[index].name,
//       //         textAlign: TextAlign.center, style: CustomStyle.defaultTitleStyle)
//       //   ],
//       // ),
//     );
//   }
// }
