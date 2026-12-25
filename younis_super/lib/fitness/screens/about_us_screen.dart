// import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:fuodz/client/models/address.dart';
import 'package:fuodz/client/models/coordinates.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_vector_icons/flutter_vector_icons.dart';
// import 'package:fuodz/fitness/utils/app_images.dart';
// import 'package:fuodz/fitness/extensions/extension_util/widget_extensions.dart';
// import 'package:fuodz/fitness/utils/app_colors.dart';
// import 'package:fuodz/fitness/extensions/shared_pref.dart';
// import 'package:fuodz/fitness/utils/app_config.dart';
// import 'package:fuodz/fitness/utils/app_constants.dart';
// import 'package:get/get.dart';
// import 'package:fuodz/fitness/utils/app_common.dart' as common;
// import 'package:fuodz/fitness/utils/launching.dart' as launching;

// class AboutUsScreen extends StatelessWidget {
//   Widget mSocialOption(String value, {Color? color}) {
//     return Image.asset(value, height: 30, width: 30, color: color).paddingAll(8);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("About Us"),
//       ),
//       bottomNavigationBar: Container(
//         height: 110,
//         child: Column(
//           children: [
//             Text("Follow Us", style: TextStyle(fontSize: 14)),
//             SizedBox(
//               height: 55,
//               child: ListView(
//                 shrinkWrap: true,
//                 scrollDirection: Axis.horizontal,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       // Use the alias to specify the correct launchUrls function
//                       mSocialOption(ic_facebook)
//                           .onTap(() {
//                         common.launchUrls(getStringAsync(FACEBOOK_URL)); // Calling the function from app_common.dart
//                       })
//                           .paddingOnly(left: 16, right: 16)
//                           .visible(getStringAsync(FACEBOOK_URL).isNotEmpty),
//                       mSocialOption(ic_instagram)
//                           .onTap(() {
//                         common.launchUrls(getStringAsync(INSTAGRAM_URL)); // Calling the function from app_common.dart
//                       })
//                           .paddingRight(16)
//                           .visible(getStringAsync(INSTAGRAM_URL).isNotEmpty),
//                       mSocialOption(ic_twitter)
//                           .onTap(() {
//                         launching.launchUrls(getStringAsync(TWITTER_URL)); // Calling the function from launching.dart
//                       })
//                           .paddingRight(16)
//                           .visible(getStringAsync(TWITTER_URL).isNotEmpty),
//                       mSocialOption(ic_linkedin)
//                           .onTap(() {
//                         launching.launchUrls(getStringAsync(LINKED_URL)); // Calling the function from launching.dart
//                       })
//                           .paddingRight(16)
//                           .visible(getStringAsync(LINKED_URL).isNotEmpty),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             SizedBox(height: 2),
//             Text(
//               getStringAsync(SITE_COPYRIGHT),
//               style: TextStyle(fontSize: 12, color: Colors.grey),
//               maxLines: 1,
//             ).visible(getStringAsync(SITE_COPYRIGHT).isNotEmpty),
//           ],
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(APP_NAME, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
//               SizedBox(height: 4),
//               Container(width: 110, height: 2, color: primaryColor),
//               SizedBox(height: 16),
//               Text(getStringAsync(SITE_DESCRIPTION), style: TextStyle(color: Colors.grey)),
//               SizedBox(height: 16),
//               Row(
//                 children: [
//                   Icon(MaterialIcons.mail_outline, color: Colors.grey),
//                   SizedBox(width: 8),
//                   Text(getStringAsync(CONTACT_EMAIL), style: TextStyle(color: Colors.grey)),
//                 ],
//               ).visible(getStringAsync(CONTACT_EMAIL).isNotEmpty),
//               SizedBox(height: 16),
//               Row(
//                 children: [
//                   Icon(MaterialIcons.support_agent, color: Colors.grey),
//                   SizedBox(width: 8),
//                   Text(getStringAsync(HELP_SUPPORT), style: TextStyle(color: Colors.grey)),
//                 ],
//               ).visible(getStringAsync(HELP_SUPPORT).isNotEmpty),
//               SizedBox(height: 16),
//               Row(
//                 children: [
//                   Icon(Ionicons.md_call_outline, color: Colors.grey),
//                   SizedBox(width: 8),
//                   Text(getStringAsync(CONTACT_NUMBER), style: TextStyle(color: Colors.grey)),
//                 ],
//               ).visible(getStringAsync(CONTACT_NUMBER).isNotEmpty),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
